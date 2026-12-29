# Regyos IA · demo

Base de conocimiento de documentos regulatorios en SQL Server 2025, para hacerle preguntas con IA. Este proyecto usa **solo datos públicos de la AEMPS**.

Fuente de los documentos y datos de medicamentos: [AEMPS, CIMA](https://cima.aemps.es). La fecha y el origen de cada ficha están en `demo_aemps.csv`. Los trámites son ficticios.

**No cargar acá datos ni documentos de ningún cliente.**

- **`demo.py`** crea los datos de la demo: productos, documentos y trámites.
- **`cargar.py`** guarda en `RegyosIA_Demo` el texto y los vectores de los documentos. Corre entero en esta PC, sin Qwen.
- **`extraer.py`** es opcional: usa Qwen para sacar de cada documento sus datos puntuales.
- **`preguntar.py`** es un chat por consola que responde consultando esa base y cita archivo y página.

Es un prototipo: ver [Qué falta](#qué-falta).

## 1. Instalar

Hace falta Python 3.13, SQL Server 2025, el ODBC Driver 18 y [Ollama](https://ollama.com), que calcula los vectores en esta PC.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
ollama pull qwen3-embedding:0.6b
.\.venv\Scripts\python.exe demo.py
```

`demo.py` se ejecuta una sola vez. Crea `RegyosDemo`, `RegyosIA_Demo` y la carpeta `documentos_demo`, con las 50 fichas técnicas de `demo_aemps.csv`. Baja de la AEMPS los PDF y sus datos; tarda unos minutos.

- **Reales (AEMPS):** productos, composición, presentaciones, laboratorios titulares y fichas.
- **Ficticios:** los trámites y el vencimiento de cada registro. Uno en España por producto y, cada cinco, otro en México.
- La AEMPS permite reproducir su contenido citando el origen y la fecha del documento. **Antes de un uso comercial, confirmarlo con la AEMPS.**

### Restaurar la base ya vectorizada

En vez de `demo.py` y `cargar.py`: la carpeta `respaldo` trae las dos bases con las 50 fichas ya cargadas. Necesita SQL Server 2025. Clonar el proyecto en `C:\Proyectos\regyos-ia-demo` (o cambiar la línea `:setvar Carpeta` de `restaurar.sql`) y ejecutar:

```powershell
sqlcmd -S "localhost\SQL2025" -E -b -f 65001 -i respaldo\restaurar.sql
```

Ollama sigue haciendo falta, para el vector de cada pregunta.

## 2. Pegar la clave de Qwen

Hace falta para preguntar y para extraer datos. **Para cargar los documentos no.**

```powershell
Copy-Item .env.example .env
notepad .env
```

Completar en `.env`:

| Dato | Qué va |
|---|---|
| `QWEN_API_KEY` | **Acá se pega la clave** |
| `QWEN_URL` | Dirección de la API del servidor. Tiene que ser compatible con OpenAI; suele terminar en `/v1` |
| `QWEN_MODELO` | Nombre exacto del modelo en ese servidor |

El `.env` queda solo en esta PC. No pegar la clave en `config.py` ni en ningún otro archivo.

En `config.py`, dentro de `remoto`, la línea `extra` apaga el razonamiento del modelo, que haría la carga más lenta y cara. Cambia según el servidor:

| Servidor | `extra` |
|---|---|
| Alibaba Model Studio | `{"enable_thinking": False}` (como está) |
| vLLM | `{"chat_template_kwargs": {"enable_thinking": False}}` |
| Ollama | `{"reasoning_effort": "none"}` |

## 3. Configurar

En `config.py`:

- `SERVIDOR` y `BASE_REGYOS`: dónde está la base de Regyos.
- `CARPETA_DOCUMENTOS`: la carpeta `files` de Regyos, que contiene las carpetas por fecha (`20260805`, `20260826`...). Puede ser de red: `r"\\servidor\archivos"`.
- `EXTRACCION` y `RESPUESTAS`: `"remoto"` usa el servidor del `.env`; `"local"` usa Ollama en esta PC. Para `"local"`, crear antes el modelo con `ollama create regyos-qwen -f Modelfile`.
- `ATRIBUTOS`: punto de partida para los nombres de los datos. La IA guarda todo lo que encuentra y crea nombres nuevos cuando hace falta. Conviene agregar acá los que necesitan una aclaración o que siempre deben llamarse igual.

**Qué sale de la PC con `"remoto"`:**

| Script | Qué viaja a Qwen |
|---|---|
| `cargar.py` | Nada |
| `extraer.py` | El texto completo de cada documento |
| `preguntar.py` | La pregunta y los fragmentos o datos encontrados, incluidos los de Regyos |

## 4. Armar la base de conocimiento

Con Ollama abierto. Empezar con pocos documentos:

```powershell
.\.venv\Scripts\python.exe cargar.py 10
```

Si está bien, cargar el resto:

```powershell
.\.venv\Scripts\python.exe cargar.py
```

- Se puede cortar y retomar: saltea lo ya cargado y reintenta lo que dio `error`.
- Busca cada archivo como lo guarda Regyos: `<FolderName>\<FileID>-<FileName>`.
- Si es un `.zip`, carga cada documento de adentro por separado, también los de zip anidados: `FileName` es el zip y `ZipEntryName` el documento.
- Para volver a cargar todo: `DELETE FROM RegyosIA_Demo.dbo.Document`.

Ver cómo salió:

```sql
SELECT FileName, ZipEntryName, Status, StatusDetail, PageCount, LoadSeconds FROM RegyosIA_Demo.dbo.Document;
```

| `Status` | Significa |
|---|---|
| `ok` | Cargado |
| `no_text` | Es un escaneo o son imágenes: necesita OCR |
| `unsupported` | No es `.pdf` ni `.docx` |
| `error` | Falló; el motivo está en `StatusDetail`. Por ejemplo, un zip dañado o con contraseña |

## 5. Extraer datos puntuales (opcional)

Sirve para listar o comparar datos que están solo adentro de los documentos, como cuáles son aptos para celíacos. Usa el texto ya cargado, no vuelve a abrir los archivos.

```powershell
.\.venv\Scripts\python.exe extraer.py --tipo "libre venta" --limite 10
```

Sin opciones, extrae todos los que falten. También se puede cortar y retomar, y se detiene solo si Qwen deja de responder.

Ver qué extrajo:

```sql
SELECT d.FileName, d.ZipEntryName, a.AttributeName, a.AttributeValue, a.PageNumber
FROM RegyosIA_Demo.dbo.DocumentAttribute a JOIN RegyosIA_Demo.dbo.Document d ON d.DocumentID = a.DocumentID
ORDER BY d.DocumentID, a.AttributeName;
```

Ver qué tipos de datos fueron apareciendo, y si alguno quedó repetido con dos nombres:

```sql
SELECT AttributeName, COUNT(DISTINCT DocumentID) AS Documents, MIN(AttributeValue) AS Example
FROM RegyosIA_Demo.dbo.DocumentAttribute GROUP BY AttributeName ORDER BY Documents DESC;
```

Tokens y tiempo de cada documento:

```sql
SELECT FileName, InputTokens, OutputTokens, ExtractionSeconds FROM RegyosIA_Demo.dbo.Document WHERE ExtractedOn IS NOT NULL;
```

Para volver a extraer: `UPDATE RegyosIA_Demo.dbo.Document SET ExtractedOn = NULL`.

## 6. Preguntar

```powershell
.\.venv\Scripts\python.exe preguntar.py
```

- ¿Qué productos contienen lactosa?
- ¿Qué dice la ficha de la leflunomida sobre el embarazo?
- ¿Qué productos duran más de 3 años?
- ¿Qué trámites hay en México y cuándo vence cada registro?

Cada pregunta es independiente: no recuerda la anterior. Antes de responder muestra qué consultó.

## Tablas de `RegyosIA_Demo`

| Tabla | Contenido |
|---|---|
| `Document` | Un registro por documento (uno por cada documento de un zip), con estado, tokens y tiempo |
| `DocumentLink` | A qué procesos y productos de Regyos corresponde el documento, con su tipo de proceso, país y tipo de documento |
| `DocumentAttribute` | Los datos que la IA leyó en el documento, con su página y la frase textual |
| `DocumentChunk` | El texto completo, en partes, con su vector |

Los nombres de los datos (`AttributeName`) van en inglés. Los valores quedan como están en el documento, salvo las declaraciones, que se guardan como `yes` o `no`.

### Productos y procesos de Regyos

No se copian: se consultan en vivo con estas vistas, así que siempre están al día.

| Vista | Contenido |
|---|---|
| `vProcess` | Procesos, con su tipo, país, estado, registro y vencimientos |
| `vProduct` | Productos |
| `vProcessProduct` | El producto tal como se declaró en cada proceso |
| `vProductIngredient` | Composición |
| `vProductPresentation` | Presentaciones |
| `vProductCompany` | Fabricantes, acondicionadores y titulares |

En las tres últimas, `Source` dice si el dato está en el producto (`product`) o en el producto dentro de un proceso (`process`).

`RegyosIA_Demo` y `RegyosDemo` tienen que estar en el mismo SQL Server. `demo.py` crea las dos, usando `crear_base.sql`.

La IA consulta con el usuario `demo_reader`, que solo puede leer estas tablas y las de Regyos que usan las vistas.

## Qué falta

- **Probar con el servidor remoto.** Hasta ahora solo se usó el modelo local `qwen3.5:9b`.
- **Revisar las fechas.** Con el modelo local, a veces toma como fecha del documento una de la bibliografía.
- **Controlar un documento contra una regulación**, a partir del texto de la norma.
- **OCR** para los documentos escaneados.
- **Avisar qué le falta a un documento**, comparándolo con los del mismo tipo, categoría y país.
- **Permisos.** `preguntar.py` ve todos los documentos, productos y procesos: no aplica los permisos por usuario de Regyos. Resolverlo antes de darle acceso a usuarios.
- **Integrarlo en Regyos.**
