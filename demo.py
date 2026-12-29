"""Crea una base de demo con la estructura de Regyos y solo datos públicos de la AEMPS.

    python demo.py

Crea RegyosDemo, RegyosIA_Demo y la carpeta documentos_demo. Los demás scripts trabajan sobre esas bases.
Los trámites son ficticios.
"""
import csv
import datetime
import json
import re
import shutil
import time
import urllib.error
import urllib.request
from pathlib import Path

from comun import conectar

BASE, BASE_IA = "RegyosDemo", "RegyosIA_Demo"
API = "https://cima.aemps.es/cima/rest/medicamento?nregistro="
CACHE, CARPETA = Path("documentos/aemps"), Path("documentos_demo")


def bajar(url):
    for intento in range(1, 6):
        time.sleep(1)  # el servidor de la AEMPS rechaza los pedidos muy seguidos
        try:
            pedido = urllib.request.Request(url, headers={"User-Agent": "regyos-demo"})
            return urllib.request.urlopen(pedido, timeout=30).read()
        except urllib.error.HTTPError as e:
            if e.code != 429 or intento == 5:
                raise
            time.sleep(5 * intento)


def leer_fichas():
    """Las fichas de demo_aemps.csv con sus datos; descarga los PDF que falten"""
    CACHE.mkdir(parents=True, exist_ok=True)
    with open("demo_aemps.csv", encoding="utf-8-sig", newline="") as f:
        fichas = list(csv.DictReader(f, delimiter=";"))
    for i, ficha in enumerate(fichas, 1):
        pdf = CACHE / ficha["archivo"]
        if not pdf.is_file():
            pdf.write_bytes(bajar(ficha["fuente"]))
        ficha["datos"] = json.loads(bajar(API + ficha["archivo"][3:-4]))
        print(f"{i}/{len(fichas)} {ficha['medicamento'][:70]}", flush=True)
    return fichas


def ejecutar(cn, archivo, antes=""):
    """Un script de sqlcmd (:setvar, GO) sobre las bases de demo"""
    sql = antes + Path(archivo).read_text(encoding="utf-8")
    sql = re.sub(r"(?m)^:setvar .*$", "", sql).replace("$(Regyos)", BASE)
    for bloque in re.split(r"(?mi)^\s*GO\s*$", sql):
        if bloque.strip():
            cur = cn.execute(bloque)
            while cur.nextset():  # sin esto se pierden los errores de las siguientes sentencias
                pass


def insertar(cn, tabla, **columnas):
    cn.execute(f"INSERT INTO dbo.[{tabla}] ({', '.join(columnas)}) VALUES ({', '.join('?' * len(columnas))})",
               *columnas.values())


def a_numero(texto):
    try:
        return round(float(str(texto).replace(".", "").replace(",", ".")), 4)
    except ValueError:
        return None


def cargar_datos(cn, fichas):
    catalogos = {}

    def catalogo(tabla, nombre, **extra):
        """El ID de ese nombre en la tabla de catálogo; lo crea la primera vez"""
        if not nombre:
            return None
        if (tabla, nombre) not in catalogos:
            catalogos[tabla, nombre] = f"{tabla}-{len(catalogos) + 1}"
            insertar(cn, tabla, **{f"{tabla}ID": catalogos[tabla, nombre], f"{tabla}Name": nombre}, **extra)
        return catalogos[tabla, nombre]

    carpeta = datetime.date.today().strftime("%Y%m%d")
    (CARPETA / carpeta).mkdir(parents=True, exist_ok=True)
    for i, ficha in enumerate(fichas, 1):
        d = ficha["datos"]
        nregistro, nombre = d["nregistro"], d["nombre"][:300]
        producto, archivo = f"demo-{nregistro}", f"demo-doc-{nregistro}"
        empresa = catalogo("Company", d["labtitular"])
        categoria = catalogo("ProductCategory", "Medicamentos")
        autorizado = datetime.date(1970, 1, 1) + datetime.timedelta(milliseconds=d["estado"]["aut"])  # hay fechas anteriores a 1970
        insertar(cn, "Product", ProductID=producto, ProductName=nombre, ProductCode=nregistro, CompanyID=empresa,
                 ProductCategoryID=categoria,
                 ATCCode=next((a["codigo"] for a in reversed(d.get("atcs") or [])), None),
                 DosageFormID=catalogo("DosageForm", (d.get("formaFarmaceutica") or {}).get("nombre")),
                 AdministrationRouteID=catalogo("AdministrationRoute", ", ".join(v["nombre"] for v in d.get("viasAdministracion") or [])),
                 ProductStatusID=catalogo("ProductStatus", "Comercializado"))
        insertar(cn, "ProductCompanyPartnership", ProductCompanyPartnershipID=producto, ProductID=producto,
                 PartnershipID=catalogo("Partnership", "Titular del Registro"), CompanyID=empresa, Active=True)
        orden = 0
        for tipo, lista in (("Activo", "principiosActivos"), ("Excipiente", "excipientes")):
            for x in d.get(lista) or []:
                orden += 1
                cantidad, unidad = x.get("cantidad"), x.get("unidad")
                insertar(cn, "ProductIngredient", ProductIngredientID=f"{producto}-{orden}", ProductID=producto,
                         IngredientTypeID=catalogo("IngredientType", tipo),
                         IngredientText=" ".join(filter(None, (x["nombre"], cantidad, unidad))),
                         Quantity=a_numero(cantidad), UnitDescription=unidad, DisplayOrder=orden, IsPlacebo=False)
        for x in d.get("presentaciones") or []:
            insertar(cn, "ProductPresentation", ProductPresentationID=f"{producto}-{x['cn']}", ProductID=producto,
                     ProductPresentationCode=x["cn"], ProductPresentationName=x["nombre"], Active=True)

        # Trámites ficticios: uno en España y, cada 5 productos, otro en México
        tramites = [("p", "España", "Nuevo Registro")] + ([("m", "México", "Modificación")] if i % 5 == 0 else [])
        for sufijo, pais, tipo_tramite in tramites:
            proceso = f"demo-{sufijo}-{nregistro}"
            insertar(cn, "Process", ProcessID=proceso, ProcessNumber=i if sufijo == "p" else 1000 + i,
                     ProcessName=f"DEMO ficticio - {nombre}"[:300], ProcessTypeID=catalogo("ProcessType", tipo_tramite),
                     CountryID=catalogo("Country", pais), CompanyID=empresa, ProductCategoryID=categoria,
                     ProcessStatusID=catalogo("ProcessStatus", "Aprobado"), ProcessDate=autorizado,
                     RegistrationCode=nregistro, RegistrationDate=autorizado,
                     RegistrationDueDate=datetime.date(2027 + i % 5, autorizado.month, min(autorizado.day, 28)),
                     Remarks="DEMO: trámite y vencimiento de registro ficticios")
            insertar(cn, "ProcessProduct", ProcessProductID=proceso, ProcessID=proceso, ProductID=producto, ProductName=nombre)

        insertar(cn, "File", FileID=archivo, FileName=ficha["archivo"], FolderName=carpeta,
                 FileSize=(CACHE / ficha["archivo"]).stat().st_size)
        insertar(cn, "ProcessStepFile", ProcessStepFileID=archivo, FileID=archivo, ProcessID=f"demo-p-{nregistro}",
                 DocumentTypeID=catalogo("DocumentType", "Ficha técnica"), Active=True,
                 Remarks=f"Fuente: AEMPS. Documento del {ficha['fecha_documento'] or 'sin fecha'}. {ficha['fuente']}"[:200])
        shutil.copy(CACHE / ficha["archivo"], CARPETA / carpeta / f"{archivo}-{ficha['archivo']}")


def main():
    master = conectar("master")
    master.autocommit = True
    existentes = [b for b in (BASE, BASE_IA) if master.execute("SELECT DB_ID(?)", b).fetchval()]
    if existentes:
        raise SystemExit(f"Ya existe: {', '.join(existentes)}. Para rehacer la demo, borrá antes esas bases.")
    fichas = leer_fichas()

    master.execute(f"CREATE DATABASE {BASE} COLLATE SQL_Latin1_General_CP1_CI_AS")
    cn = conectar(BASE)
    ejecutar(cn, "demo_esquema.sql")
    cargar_datos(cn, fichas)
    cn.commit()
    ejecutar(master, "crear_base.sql")
    print(f"\nListo: {len(fichas)} productos en {BASE}. Ahora ejecutá: python cargar.py")


if __name__ == "__main__":
    main()
