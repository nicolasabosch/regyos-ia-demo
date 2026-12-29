"""Carga en RegyosIA_Demo el texto y los vectores de los documentos registrados en Regyos.

No usa Qwen: solo el modelo pequeño de vectores. Se puede cortar y retomar.

    python cargar.py        todos los que falten
    python cargar.py 10     solo los primeros 10 que encuentre
"""
import sys
import time
from functools import partial
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile

import docx
from openai import APIConnectionError, NotFoundError
from pypdf import PdfReader

import config
from comun import conectar, vectorizar

LARGO_FRAGMENTO = 1500

SQL_VINCULOS = """
WITH v AS (
    SELECT x.FileID, x.DocumentTypeID, x.ExpirationDate, z.CountryID, z.CompanyID, pp.ProductID, NULL AS ProductCategoryID, z.ProcessID
    FROM dbo.ProcessStepFile x
    JOIN dbo.Process z ON z.ProcessID = x.ProcessID
    LEFT JOIN dbo.ProcessProduct pp ON pp.ProcessID = z.ProcessID
    WHERE x.Active = 1 AND z.DeletedOn IS NULL
    UNION ALL
    SELECT x.FileID, x.DocumentTypeID, x.ExpirationDate, NULL, NULL, x.ProductID, NULL, NULL FROM dbo.ProductFile x
    UNION ALL
    SELECT x.FileID, x.DocumentTypeID, x.ExpirationDate, NULL, NULL, pr.ProductID, NULL, NULL
    FROM dbo.ProductPresentationFile x
    JOIN dbo.ProductPresentation pr ON pr.ProductPresentationID = x.ProductPresentationID
    UNION ALL
    SELECT x.FileID, x.DocumentTypeID, x.ExpirationDate, NULL, x.CompanyID, NULL, NULL, NULL FROM dbo.CompanyFile x
    UNION ALL
    SELECT x.FileID, x.DocumentTypeID, NULL, NULL, NULL, NULL, x.ProductCategoryID, NULL FROM dbo.ProductCategoryFile x
)
SELECT DISTINCT z.ProcessID, z.ProcessName, t.ProcessTypeName, p.ProductID, p.ProductName, k.ProductCategoryName, s.ProductSubCategoryName,
    d.DocumentTypeName, c.CountryName, e.CompanyName, v.ExpirationDate
FROM v
LEFT JOIN dbo.Process z ON z.ProcessID = v.ProcessID
LEFT JOIN dbo.ProcessType t ON t.ProcessTypeID = z.ProcessTypeID
LEFT JOIN dbo.Product p ON p.ProductID = v.ProductID
LEFT JOIN dbo.ProductCategory k ON k.ProductCategoryID = COALESCE(p.ProductCategoryID, v.ProductCategoryID)
LEFT JOIN dbo.ProductSubCategory s ON s.ProductSubCategoryID = p.ProductSubCategoryID
LEFT JOIN dbo.DocumentType d ON d.DocumentTypeID = v.DocumentTypeID
LEFT JOIN dbo.Country c ON c.CountryID = COALESCE(v.CountryID, p.CountryID)
LEFT JOIN dbo.Company e ON e.CompanyID = COALESCE(v.CompanyID, p.CompanyID)
WHERE v.FileID = ?
"""

def abrir_zip(abrir, nombre=None):
    """Por cada documento del zip, su nombre y la función que lo lee. Entra también en los zip de adentro"""
    try:
        archivo = ZipFile(abrir(), metadata_encoding="cp850")  # acentos de los zip hechos en Windows
    except Exception as e:
        def fallar(error=e):
            raise error
        yield nombre, fallar
        return
    with archivo:
        for entrada in archivo.infolist():
            ruta = f"{nombre}/{entrada.filename}" if nombre else entrada.filename
            if entrada.is_dir() or "__MACOSX/" in ruta:
                continue
            leer = partial(archivo.read, entrada)
            if ruta.lower().endswith(".zip"):
                yield from abrir_zip(lambda: BytesIO(leer()), ruta)
            else:
                yield ruta, leer


def leer_paginas(contenido, extension):
    if extension == ".pdf":
        return [(p.extract_text() or "").replace("\x00", "") for p in PdfReader(BytesIO(contenido)).pages]
    lineas = []
    for bloque in docx.Document(BytesIO(contenido)).iter_inner_content():
        if hasattr(bloque, "rows"):
            lineas += [" | ".join(c.text for c in fila.cells) for fila in bloque.rows]
        else:
            lineas.append(bloque.text)
    return ["\n".join(lineas)]  # Word no guarda los números de página


def fragmentar(paginas):
    for numero, texto in enumerate(paginas, 1):
        actual = ""
        for linea in filter(None, (l.strip() for l in texto.splitlines())):
            if actual and len(actual) + len(linea) > LARGO_FRAGMENTO:
                yield numero, actual
                actual = actual[-200:]  # se repite el final para no cortar ideas
            actual += "\n" + linea
        if len(actual) > 80:  # descarta páginas con solo el encabezado
            yield numero, actual


def cargar(cn, documento, en_zip, leer, vinculos):
    file_id, carpeta, nombre = documento
    inicio = time.time()
    estado, detalle, paginas, fragmentos, vectores = "ok", None, [], [], []
    extension = Path(en_zip or nombre).suffix.lower()
    try:
        if extension not in (".pdf", ".docx", ".zip"):  # un .zip llega acá solo si no se pudo abrir
            estado = "unsupported"
        else:
            paginas = leer_paginas(leer(), extension)
            fragmentos = list(fragmentar(paginas))
            if not fragmentos:
                estado, detalle = "no_text", "Es un escaneo o son imágenes: necesita OCR"
            else:
                vectores = vectorizar([t for _, t in fragmentos])
    except (APIConnectionError, NotFoundError):
        raise SystemExit("No responde el modelo de vectores: revisá que Ollama esté abierto y que esté descargado. Lo ya cargado quedó guardado.")
    except Exception as e:
        estado, detalle, fragmentos = "error", f"{type(e).__name__}: {e}"[:500], []

    cur = cn.cursor()
    cur.execute("DELETE FROM dbo.Document WHERE FileID = ? AND (ZipEntryName IS NULL OR ZipEntryName COLLATE Latin1_General_BIN2 = ?)", file_id, en_zip)
    documento_id = cur.execute(
        "INSERT INTO dbo.Document (FileID, FolderName, FileName, ZipEntryName, Status, StatusDetail, PageCount, LoadSeconds) "
        "OUTPUT inserted.DocumentID VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        file_id, carpeta, nombre, en_zip, estado, detalle, len(paginas) or None, round(time.time() - inicio),
    ).fetchval()
    for v in vinculos:
        cur.execute(
            "INSERT INTO dbo.DocumentLink (DocumentID, ProcessID, ProcessName, ProcessTypeName, ProductID, ProductName, ProductCategoryName, ProductSubCategoryName, DocumentTypeName, CountryName, CompanyName, ExpirationDate) "
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", documento_id, *v)
    for (pagina, texto), vector in zip(fragmentos, vectores):
        cur.execute(
            "INSERT INTO dbo.DocumentChunk (DocumentID, PageNumber, ChunkText, Embedding) VALUES (?, ?, ?, CAST(CAST(? AS nvarchar(max)) AS vector(1024)))",
            documento_id, pagina, texto, vector)
    cn.commit()
    print(f"[{estado}] {carpeta}/{nombre}{" > " + en_zip if en_zip else ""}: {len(paginas)} pág, {len(fragmentos)} fragmentos, "
          f"{time.time() - inicio:.0f} s {detalle or ''}", flush=True)


def main():
    limite = int(sys.argv[1]) if len(sys.argv) > 1 else None
    regyos, ia = conectar(config.BASE_REGYOS), conectar(config.BASE_IA)
    hechos = {tuple(f) for f in ia.execute("SELECT FileID, ZipEntryName FROM dbo.Document WHERE Status <> 'error'")}
    archivos = regyos.execute("SELECT FileID, FolderName, FileName FROM dbo.[File] ORDER BY FolderName DESC, FileID").fetchall()
    cargados = ya_estaban = no_encontrados = 0
    for d in archivos:
        ruta = Path(config.CARPETA_DOCUMENTOS) / (d[1] or "") / f"{d[0]}-{d[2]}"  # así los guarda Regyos
        if (d[0], None) in hechos:
            ya_estaban += 1
            continue
        if not ruta.is_file():
            no_encontrados += 1
            continue
        vinculos = regyos.execute(SQL_VINCULOS, d[0]).fetchall()
        es_zip = ruta.suffix.lower() == ".zip"
        for en_zip, leer in abrir_zip(lambda: ruta) if es_zip else [(None, ruta.read_bytes)]:
            if (d[0], en_zip) in hechos:
                ya_estaban += 1
            elif cargados != limite:
                cargar(ia, d, en_zip, leer, vinculos)
                cargados += 1
        if cargados == limite:
            break
    print(f"\nDocumentos procesados: {cargados}. Ya estaban: {ya_estaban}. Archivos no encontrados en '{config.CARPETA_DOCUMENTOS}': {no_encontrados}")


if __name__ == "__main__":
    main()
