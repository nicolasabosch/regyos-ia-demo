"""Extrae con la IA los datos puntuales de los documentos ya cargados. Es opcional.

    python extraer.py                              todos los que falten
    python extraer.py --tipo "libre venta"         solo los de ese tipo de documento
    python extraer.py --limite 10                  solo los primeros 10
"""
import argparse
import json
import re
import time
import unicodedata

from openai import APIConnectionError, AuthenticationError, NotFoundError

import config
from comun import cliente, conectar, nombres_atributos

LARGO_SECCION = 10000  # lo que lee la IA de una vez

SQL_PENDIENTES = """
SELECT d.DocumentID, d.FileName, d.ZipEntryName
FROM dbo.Document d
WHERE d.Status = 'ok' AND d.ExtractedOn IS NULL
    AND (? = '' OR EXISTS (SELECT 1 FROM dbo.DocumentLink l WHERE l.DocumentID = d.DocumentID AND l.DocumentTypeName LIKE '%' + ? + '%'))
ORDER BY d.DocumentID
"""

INSTRUCCIONES = """Extraés datos de documentos de asuntos regulatorios.
Anotá TODOS los datos concretos sobre el producto, la empresa o el documento que haya en el texto: identificación, composición, características, valores, fechas, condiciones, advertencias, certificaciones, declaraciones (por ejemplo, apto para celíacos), etc.

Nombres de datos ya usados. Si uno corresponde, usalo tal cual; si ninguno corresponde, creá uno nuevo, corto, en inglés, en minúsculas y con guiones bajos (por ejemplo, gluten_free):
{nombres}

Reglas:
- "cita" es la frase del texto donde está el dato, copiada literal y lo más corta posible.
- "valor" es el dato, corto y en el idioma del texto. Si es una declaración, "yes" o "no".
- Anotá solo lo que el texto dice. No deduzcas ni completes con lo que sabés. No anotes que un dato falta.
- Si un dato tiene varios valores, un elemento por cada uno. Si hay una lista de excipientes o ingredientes, separala: cada uno es un elemento de "ingredient".
- No anotes explicaciones generales, estudios ni bibliografía.
- "numero" es la cantidad del valor como número y "unidad" su unidad; si no hay cantidad, null.

Respondé solo un JSON:
{{"atributos": [{{"nombre": "...", "valor": "...", "cita": "...", "numero": null, "unidad": null}}]}}"""


ESQUEMA = {"type": "json_schema", "json_schema": {"name": "atributos", "strict": True, "schema": {
    "type": "object", "additionalProperties": False, "required": ["atributos"],
    "properties": {"atributos": {"type": "array", "items": {
        "type": "object", "additionalProperties": False, "required": ["nombre", "valor", "cita", "numero", "unidad"],
        "properties": {
            "nombre": {"type": "string"},
            "valor": {"type": "string"},
            "cita": {"type": "string"},
            "numero": {"type": ["number", "null"]},
            "unidad": {"type": ["string", "null"]},
        }}}}}}}


def normalizar(texto):
    sin_acentos = unicodedata.normalize("NFD", texto.lower())
    return re.sub(r"[^a-z0-9]", "", sin_acentos)


def a_numero(valor):
    try:
        return round(float(valor), 4)
    except (TypeError, ValueError):
        return None


def extraer_atributos(paginas, nombres):
    secciones = [[]]
    for numero, texto in paginas:
        for i in range(0, len(texto), LARGO_SECCION):
            parte = texto[i : i + LARGO_SECCION]
            if secciones[-1] and sum(len(t) for _, t in secciones[-1]) + len(parte) > LARGO_SECCION:
                secciones.append([])
            secciones[-1].append((numero, parte))

    proveedor = config.PROVEEDORES[config.EXTRACCION]
    sistema = INSTRUCCIONES.format(nombres=nombres)
    encontrados, entrada, salida = {}, 0, 0
    for seccion in secciones:
        respuesta = cliente(proveedor).chat.completions.create(
            model=proveedor["modelo"],
            messages=[
                {"role": "system", "content": sistema},
                {"role": "user", "content": "\n".join(t for _, t in seccion)},
            ],
            response_format=ESQUEMA,
            max_tokens=8000,
            extra_body=proveedor["extra"],
        )
        entrada += respuesta.usage.prompt_tokens
        salida += respuesta.usage.completion_tokens
        contenido = respuesta.choices[0].message.content
        # Algunos modelos envuelven el JSON en ```json
        datos = json.loads(contenido[contenido.find("{") : contenido.rfind("}") + 1])
        for a in datos["atributos"]:
            # "Gluten Free" y "gluten_free" son el mismo dato
            nombre = "_".join(filter(None, map(normalizar, re.split(r"[\W_]+", str(a.get("nombre"))))))[:50]
            valor = str(a.get("valor") or "").strip()[:1000]
            cita = str(a.get("cita") or "").strip()[:1000]
            clave = normalizar(cita)
            # Solo se guarda lo que está textual en el documento: descarta inventos y da la página
            pagina = next((n for n, t in seccion if len(clave) > 2 and clave in normalizar(t)), None)
            if nombre and valor and pagina:
                unidad = str(a["unidad"])[:50] if a.get("unidad") else None
                encontrados.setdefault((nombre, normalizar(valor)), (nombre, valor, a_numero(a.get("numero")), unidad, pagina, cita))
    return list(encontrados.values()), entrada, salida


def leer_guardado(cn, documento_id):
    """El texto de cada página, armado con los fragmentos de la base"""
    paginas = {}
    for pagina, texto in cn.execute(
            "SELECT PageNumber, ChunkText FROM dbo.DocumentChunk WHERE DocumentID = ? ORDER BY DocumentChunkID", documento_id):
        paginas.setdefault(pagina, []).append(texto)
    return [(pagina, "\n".join(textos)) for pagina, textos in paginas.items()]


def main():
    argumentos = argparse.ArgumentParser()
    argumentos.add_argument("--tipo", default="")
    argumentos.add_argument("--limite", type=int)
    opciones = argumentos.parse_args()

    cn = conectar(config.BASE_IA)
    pendientes = cn.execute(SQL_PENDIENTES, opciones.tipo, opciones.tipo).fetchall()[: opciones.limite]
    print(f"Documentos a extraer: {len(pendientes)}")
    for documento_id, archivo, en_zip in pendientes:
        nombre = f"{archivo} > {en_zip}" if en_zip else archivo
        inicio = time.time()
        try:
            atributos, entrada, salida = extraer_atributos(leer_guardado(cn, documento_id), nombres_atributos(cn))
        except (APIConnectionError, AuthenticationError, NotFoundError) as e:
            raise SystemExit(f"La IA no responde, o rechazó la clave o el modelo: {e} Lo ya extraído quedó guardado.")
        except Exception as e:  # queda pendiente para la próxima
            print(f"[error] {nombre}: {type(e).__name__}: {e}", flush=True)
            continue
        segundos = round(time.time() - inicio)
        cn.execute("DELETE FROM dbo.DocumentAttribute WHERE DocumentID = ?", documento_id)
        for a in atributos:
            cn.execute("INSERT INTO dbo.DocumentAttribute (DocumentID, AttributeName, AttributeValue, NumericValue, Unit, PageNumber, Quote) VALUES (?, ?, ?, ?, ?, ?, ?)", documento_id, *a)
        cn.execute(
            "UPDATE dbo.Document SET ExtractedOn = SYSDATETIMEOFFSET(), InputTokens = ?, OutputTokens = ?, ExtractionSeconds = ?, "
            "LastModifiedOn = SYSDATETIMEOFFSET(), LastModifiedBy = 'RegyosIA_Demo' WHERE DocumentID = ?", entrada, salida, segundos, documento_id)
        cn.commit()
        print(f"[ok] {nombre}: {len(atributos)} datos, tokens {entrada}+{salida}, {segundos} s", flush=True)


if __name__ == "__main__":
    main()
