# Regyos IA · demo

Un asistente que responde preguntas sobre documentos de medicamentos y cita de qué archivo y página sacó cada dato. Usa **solo datos públicos de la AEMPS**: 50 fichas técnicas, con sus productos, composición, presentaciones y laboratorios.

Fuente: [AEMPS, CIMA](https://cima.aemps.es). La fecha y el origen de cada ficha están en `demo_aemps.csv`. **Los trámites y sus vencimientos son ficticios.** La AEMPS permite reproducir su contenido citando origen y fecha; antes de un uso comercial, confirmarlo con ellos.

**No cargar acá datos ni documentos de ningún cliente.**

## Cómo funciona

1. Cada documento se corta en fragmentos, y un modelo chico (`qwen3-embedding:0.6b`, en tu PC) convierte cada uno en un vector. Ya está hecho: viene en `respaldo`.
2. Cuando preguntás, el mismo modelo convierte la pregunta en un vector y SQL Server busca los fragmentos más parecidos.
3. Qwen, en su servidor, lee lo encontrado y redacta la respuesta. También puede consultar productos y trámites con SQL.

| Base | Contenido |
|---|---|
| `RegyosDemo` | Productos y trámites, con la estructura de Regyos |
| `RegyosIA_Demo` | Textos, vectores y datos de los documentos |

## Poner en marcha en otra PC

Seguir los pasos en orden, en PowerShell. No hay que volver a calcular los vectores. No hace falta placa de video.

### 1. Instalar los programas

| Programa | Para qué |
|---|---|
| [SQL Server 2025](https://www.microsoft.com/sql-server/sql-server-downloads) (sirve Express, gratis) | Las bases. Las versiones anteriores no manejan vectores |
| [ODBC Driver 18 for SQL Server](https://learn.microsoft.com/sql/connect/odbc/download-odbc-driver-for-sql-server) | Que Python se conecte a SQL Server |
| [sqlcmd](https://learn.microsoft.com/sql/tools/sqlcmd/sqlcmd-utility) | Ejecutar el script de la base |
| [Python 3.13](https://www.python.org/downloads/) | Los programas del proyecto |
| [Ollama](https://ollama.com) | El modelo que hace el vector de cada pregunta |
| [Git](https://git-scm.com/downloads) | Bajar el proyecto |

### 2. Bajar el proyecto

```powershell
git clone https://github.com/nicolasabosch/regyos-ia-demo.git C:\Proyectos\regyos-ia-demo
```

```powershell
cd C:\Proyectos\regyos-ia-demo
```

Todos los comandos que siguen se ejecutan desde esa carpeta.

### 3. Crear las bases, ya con los vectores

```powershell
sqlcmd -S "localhost\SQL2025" -E -b -x -f 65001 -i respaldo\base_completa.sql
```

`localhost\SQL2025` es el nombre de la instancia. Si la tuya se llama distinto, cambiarlo acá y en `SERVIDOR`, dentro de `config.py`.

Al terminar tiene que mostrar **50 documentos y 2417 fragmentos**.

### 4. Instalar las librerías y el modelo chico

```powershell
python -m venv .venv
```

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

```powershell
ollama pull qwen3-embedding:0.6b
```

El modelo pesa unos 640 MB y se baja una sola vez.

### 5. Poner la clave de Qwen

```powershell
Copy-Item .env.example .env
```

```powershell
notepad .env
```

| Dato | Qué va |
|---|---|
| `QWEN_URL` | Dirección de la API del servidor. Tiene que ser compatible con OpenAI; suele terminar en `/v1` |
| `QWEN_API_KEY` | La clave |
| `QWEN_MODELO` | Nombre exacto del modelo en ese servidor |

El `.env` queda solo en esa PC y no se sube a GitHub. No pegar la clave en ningún otro archivo.

En `config.py`, dentro de `remoto`, la línea `extra` apaga el razonamiento del modelo, que lo haría más lento. Cambia según el programa del servidor:

| Servidor | `extra` |
|---|---|
| Alibaba Model Studio | `{"enable_thinking": False}` (como está) |
| vLLM | `{"chat_template_kwargs": {"enable_thinking": False}}` |
| Ollama | `{"reasoning_effort": "none"}` |

### 6. Preguntar

Con Ollama abierto:

```powershell
.\.venv\Scripts\python.exe preguntar.py
```

Preguntas para probar:

- ¿Qué productos contienen lactosa?
- ¿Qué dice la ficha de la leflunomida sobre el embarazo?
- ¿Qué productos duran más de 3 años?
- ¿Qué trámites hay en México y cuándo vence cada registro?

Antes de responder muestra qué consultó. Cada pregunta es independiente: no recuerda la anterior. Enter sin texto para salir.

**Qué sale de la PC:** la pregunta y los fragmentos o datos encontrados. Los documentos completos no.

## Sin Qwen remoto: contestar con un modelo local

No necesita clave y no sale nada de la PC, pero es bastante más lento (más de un minuto por pregunta en una notebook sin placa NVIDIA). El modelo ocupa unos 9 GB de memoria.

```powershell
ollama pull qwen3.5:9b
```

```powershell
ollama create regyos-qwen -f Modelfile
```

Después, en `config.py`, poner `RESPUESTAS = "local"`.

## Si algo falla

| Mensaje o síntoma | Qué hacer |
|---|---|
| `Ya existe RegyosDemo o RegyosIA_Demo` | Las bases ya están creadas. No se cambió nada. Para rehacerlas, borrarlas antes (ver abajo) |
| `sqlcmd` no se reconoce | Instalarlo (paso 1) y abrir otra terminal |
| Error de certificado al usar `sqlcmd` | Agregar `-C` al comando |
| No encuentra el servidor o la instancia | Revisar el nombre en el comando y en `SERVIDOR` de `config.py` |
| `Connection error` al preguntar | Abrir Ollama, o revisar `QWEN_URL` |
| `Faltan datos del servidor` | Completar el `.env` (paso 5) |
| Cada pregunta tarda unos segundos de más | En `config.py`, cambiar `localhost` por `127.0.0.1` en la URL de `VECTORES` |

Para borrar las dos bases de la demo y empezar de nuevo:

```powershell
sqlcmd -S "localhost\SQL2025" -E -b -Q "DROP DATABASE RegyosIA_Demo; DROP DATABASE RegyosDemo"
```

## Armar la base desde cero (no hace falta si usaste el script)

`demo.py` crea las bases y baja los PDF de la AEMPS a `documentos_demo`. `cargar.py` calcula los vectores. Usarlos en lugar del paso 3, después del paso 4:

```powershell
.\.venv\Scripts\python.exe demo.py
```

```powershell
.\.venv\Scripts\python.exe cargar.py
```

En una notebook con gráfica Intel Arc, la carga de las 50 fichas tardó unos 7 minutos. Se puede cortar y retomar: saltea lo ya cargado y reintenta lo que dio `error`. `cargar.py 10` carga solo los primeros 10.

`cargar.py` lee PDF, Word y zip. No hace OCR: los documentos escaneados quedan como `no_text`.

```sql
SELECT FileName, Status, StatusDetail, PageCount, LoadSeconds FROM RegyosIA_Demo.dbo.Document;
```

Otra forma de copiar las bases es restaurar los `.bak` de `respaldo` con `respaldo\restaurar.sql`; las instrucciones están al principio de ese archivo.

## Extraer datos puntuales (opcional)

Sirve para listar o comparar datos que están solo adentro de los documentos, como cuáles son aptos para celíacos. Le manda a Qwen **el texto completo** de cada documento.

```powershell
.\.venv\Scripts\python.exe extraer.py --limite 10
```

Sin opciones extrae todos los que falten. `--tipo` filtra por tipo de documento. Lo extraído queda en `DocumentAttribute`, con la página y la frase textual:

```sql
SELECT d.FileName, a.AttributeName, a.AttributeValue, a.PageNumber
FROM RegyosIA_Demo.dbo.DocumentAttribute a JOIN RegyosIA_Demo.dbo.Document d ON d.DocumentID = a.DocumentID
ORDER BY d.DocumentID, a.AttributeName;
```

## Tablas y vistas de `RegyosIA_Demo`

| Tabla | Contenido |
|---|---|
| `Document` | Un registro por documento, con estado, tokens y tiempo |
| `DocumentLink` | A qué productos y trámites corresponde cada documento |
| `DocumentAttribute` | Datos que la IA leyó en el documento |
| `DocumentChunk` | El texto completo, en fragmentos, con su vector |

| Vista (lee `RegyosDemo` en vivo) | Contenido |
|---|---|
| `vProcess` | Trámites, con tipo, país, estado y vencimientos |
| `vProduct` | Productos |
| `vProcessProduct` | El producto tal como se declaró en cada trámite |
| `vProductIngredient` | Composición |
| `vProductPresentation` | Presentaciones |
| `vProductCompany` | Fabricantes y titulares |

Las dos bases tienen que estar en el mismo SQL Server. La IA consulta con el usuario `demo_reader`, que solo puede leer.

## Qué falta

Es un prototipo.

- **Probar las respuestas con el Qwen remoto.**
- **Controlar un documento contra una regulación.**
- **Avisar qué le falta a un documento**, comparándolo con otros del mismo tipo y categoría.
- **OCR** para documentos escaneados.
- **Permisos por usuario**: hoy quien pregunta ve todo.
- **Interfaz web** e integración con Regyos.
