import os

from dotenv import load_dotenv

load_dotenv()  # lee el archivo .env, donde va la clave

SERVIDOR = r"localhost\SQL2025"
BASE_REGYOS = "RegyosDemo"  # datos públicos de la AEMPS, creados con demo.py. Solo se lee
BASE_IA = "RegyosIA_Demo"

# Carpeta con las subcarpetas por fecha. La llena demo.py
CARPETA_DOCUMENTOS = "documentos_demo"

PROVEEDORES = {
    "local": {
        "url": "http://localhost:11434/v1",  # para usar otra PC: http://IP-DE-LA-PC:11434/v1
        "clave": "ollama",
        "modelo": "regyos-qwen",  # se crea con el Modelfile
        "extra": {"reasoning_effort": "none"},
    },
    "remoto": {
        "url": os.environ.get("QWEN_URL"),
        "clave": os.environ.get("QWEN_API_KEY"),
        "modelo": os.environ.get("QWEN_MODELO"),
        "extra": {"enable_thinking": False},  # depende del servidor: ver README
    },
}

EXTRACCION = "remoto"  # quién extrae los datos puntuales (extraer.py): "local" o "remoto"
RESPUESTAS = "remoto"  # quién contesta las preguntas: "local" o "remoto"

# Si se cambia este modelo hay que volver a cargar todo: los vectores no son compatibles
VECTORES = {
    "url": "http://localhost:11434/v1",
    "clave": "ollama",
    "modelo": "qwen3-embedding:0.6b",
}

# Punto de partida: la IA guarda todos los datos que encuentra y agrega nombres nuevos.
# Acá van los que conviene que siempre se llamen igual o que necesitan aclaración
ATRIBUTOS = {
    "manufacturer": "empresa que fabrica el producto",
    "registration_holder": "titular del registro o de la autorización",
    "manufacturing_country": "país donde se fabrica",
    "registration_number": "número de registro sanitario o de autorización",
    "issue_date": "fecha de emisión, versión o última revisión de este documento. No sirven las fechas de la bibliografía ni las de consulta",
    "expiration_date": "fecha hasta la que es válido este documento o registro, solo si el texto dice que vence o es válido hasta. Una fecha de revisión NO es un vencimiento",
    "shelf_life": "período de validez del producto, por ejemplo 24 meses",
    "storage_conditions": "condiciones de conservación o almacenamiento",
    "dosage_form": "forma farmacéutica o presentación física",
    "administration_route": "vía de administración",
    "active_ingredient": "cada principio activo de la composición, con su cantidad",
    "ingredient": "cada excipiente o ingrediente de la lista de excipientes o de la composición, uno por elemento",
    "calories": "valor energético, en kcal",
}
