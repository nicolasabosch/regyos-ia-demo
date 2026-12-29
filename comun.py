import struct

import pyodbc
from openai import OpenAI

import config

# El pool reutilizaría conexiones que quedaron fijas en demo_reader
pyodbc.pooling = False


def leer_datetimeoffset(valor):
    anio, mes, dia, h, m, s = struct.unpack("<6h", valor[:12])
    return f"{anio}-{mes:02}-{dia:02} {h:02}:{m:02}:{s:02}"


def conectar(base):
    cn = pyodbc.connect(
        f"DRIVER={{ODBC Driver 18 for SQL Server}};SERVER={config.SERVIDOR};DATABASE={base};"
        "Trusted_Connection=yes;TrustServerCertificate=yes",
        timeout=5,
    )
    cn.add_output_converter(-155, leer_datetimeoffset)  # pyodbc no soporta datetimeoffset
    return cn


def cliente(proveedor):
    if not (proveedor["url"] and proveedor["clave"] and proveedor["modelo"]):
        raise SystemExit("Faltan datos del servidor: completá QWEN_URL, QWEN_API_KEY y QWEN_MODELO en el archivo .env")
    return OpenAI(base_url=proveedor["url"], api_key=proveedor["clave"], timeout=600)


def vectorizar(textos):
    vectores = []
    for i in range(0, len(textos), 10):  # máximo de textos por pedido en la API de Qwen
        datos = cliente(config.VECTORES).embeddings.create(
            model=config.VECTORES["modelo"], input=textos[i : i + 10], dimensions=1024
        )
        vectores += [str(d.embedding) for d in datos.data]
    return vectores


def nombres_atributos(cn):
    """Los de config.py más los 200 más usados que fueron apareciendo en los documentos."""
    usados = [n for (n,) in cn.execute(
        "SELECT TOP 200 AttributeName FROM dbo.DocumentAttribute GROUP BY AttributeName ORDER BY COUNT(DISTINCT DocumentID) DESC, AttributeName")]
    return "\n".join([f"- {n}: {d}" for n, d in config.ATRIBUTOS.items()] + [f"- {n}" for n in usados if n not in config.ATRIBUTOS])
