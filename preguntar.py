"""Chat por consola sobre los documentos cargados en RegyosIA_Demo."""
import json

import config
from comun import cliente, conectar, nombres_atributos, vectorizar

MAX_FILAS = 100

SISTEMA = """Respondés preguntas sobre productos, procesos (trámites) y documentos de asuntos regulatorios usando solo lo que devuelven tus herramientas.

- consultar_sql: para listar, contar, comparar o buscar datos puntuales de productos, procesos y documentos.
- buscar_texto: para saber qué dice un documento sobre un tema (embarazo, dosis, advertencias).
Antes de decir que algo no está, probá con las dos herramientas.

Tablas y vistas (SQL Server, esquema dbo):
{esquema}

Datos cargados en el sistema Regyos:
- vProcess: procesos. Cada uno es de un tipo y un país. Un producto puede tener varios, en distintos países.
- vProduct: productos. vProcessProduct: el producto tal como se declaró en cada proceso.
- vProductIngredient (composición), vProductPresentation (presentaciones) y vProductCompany (fabricante, acondicionador, titular): Source es "product" si está cargado en el producto, o "process" si es del producto dentro de un proceso.
- La información puede estar solo en el producto o solo en el proceso: consultá los dos. Si preguntan por un proceso o un país, vale lo del proceso. Si difieren, mostrá los dos y aclaralo.
- IngredientName suele traer también la cantidad, por ejemplo "ACETAMINOFEN 500 mg": buscalo con LIKE. Quantity y UnitDescription casi nunca están cargados.
- "N/A" o vacío significa que el dato no está cargado.

Datos leídos de los documentos:
- Document: documentos. Si FileName es un zip, ZipEntryName es el documento de adentro. DocumentLink: a qué procesos y productos corresponde cada uno; puede tener varias filas.
- DocumentAttribute: datos que figuran en el documento; Quote es la frase textual. Solo están los de documentos con ExtractedOn no nulo: para el resto usá buscar_texto, y si la respuesta depende de un listado, aclará que puede estar incompleto.
- Lo que dice un documento puede no coincidir con lo cargado en Regyos: si difieren, aclaralo.

Valores más usados de AttributeName (puede haber otros; un mismo dato puede tener más de un nombre):
{atributos}
Los nombres están en inglés y los valores en el idioma del documento, salvo las declaraciones, que son "yes" o "no".
Una sustancia puede figurar como active_ingredient o como ingredient: buscala por AttributeValue, sin filtrar por AttributeName.
Que un documento no tenga un dato no significa que la respuesta sea "no": significa que no lo informa.

Reglas:
- Citá siempre de dónde sale cada dato: el archivo (y el documento de adentro, si es un zip) y la página, o Regyos (producto o número de proceso).
- Si no lo encontrás, decí que no está ni en Regyos ni en los documentos cargados. No completes con conocimiento propio.
- Para textos usá LIKE '%...%'. Respondé en español y en texto plano."""

SQL_ESQUEMA = """
SELECT o.name, STRING_AGG(CAST(c.name AS varchar(max)), ', ') WITHIN GROUP (ORDER BY c.column_id)
FROM sys.objects o JOIN sys.columns c ON c.object_id = o.object_id
WHERE o.type IN ('U', 'V') AND o.name <> 'DocumentChunk'
    AND c.name NOT IN ('CreatedOn', 'CreatedBy', 'LastModifiedOn', 'LastModifiedBy')
GROUP BY o.name ORDER BY o.name
"""

HERRAMIENTAS = [
    {"type": "function", "function": {
        "name": "consultar_sql",
        "description": "Ejecuta una consulta SELECT de T-SQL y devuelve hasta 100 filas.",
        "parameters": {"type": "object", "properties": {"sql": {"type": "string"}}, "required": ["sql"]}}},
    {"type": "function", "function": {
        "name": "buscar_texto",
        "description": "Busca por significado en el texto de los documentos y devuelve los 8 fragmentos más parecidos.",
        "parameters": {"type": "object", "properties": {
            "consulta": {"type": "string", "description": "Qué se busca, en una frase"},
            "producto": {"type": "string", "description": "Opcional: parte del nombre del producto, para buscar solo en sus documentos"},
        }, "required": ["consulta"]}}},
]


def consultar(sql, *parametros):
    cn = conectar(config.BASE_IA)
    try:
        cn.timeout = 30
        cn.execute("EXECUTE AS LOGIN = 'demo_reader' WITH NO REVERT")
        cur = cn.execute(sql, *parametros)
        filas = cur.fetchmany(MAX_FILAS)
        return "\n".join("\t".join(map(str, f)) for f in [[d[0] for d in cur.description], *filas]) if filas else "Sin resultados"
    finally:
        cn.close()


def consultar_sql(sql):
    print(f"  [SQL] {sql}")
    return consultar(sql)


def buscar_texto(consulta, producto=""):
    print(f"  [Búsqueda] {consulta}" + (f" | producto: {producto}" if producto else ""))
    vector = vectorizar([f"Instruct: Encontrá los pasajes que responden la pregunta\nQuery: {consulta}"])[0]
    return consultar(
        """SELECT TOP 8 d.FileName, d.ZipEntryName, c.PageNumber,
            (SELECT STRING_AGG(p.ProductName, ', ') FROM (SELECT DISTINCT ProductName FROM dbo.DocumentLink WHERE DocumentID = d.DocumentID) p) AS ProductName,
            c.ChunkText
        FROM dbo.DocumentChunk c JOIN dbo.Document d ON d.DocumentID = c.DocumentID
        WHERE ? = '' OR EXISTS (SELECT 1 FROM dbo.DocumentLink l WHERE l.DocumentID = d.DocumentID AND l.ProductName LIKE '%' + ? + '%')
        ORDER BY VECTOR_DISTANCE('cosine', c.Embedding, CAST(CAST(? AS nvarchar(max)) AS vector(1024)))""",
        producto, producto, vector)


def responder(mensajes):
    proveedor = config.PROVEEDORES[config.RESPUESTAS]
    for _ in range(8):
        mensaje = cliente(proveedor).chat.completions.create(
            model=proveedor["modelo"], messages=mensajes, tools=HERRAMIENTAS, extra_body=proveedor["extra"]
        ).choices[0].message
        mensajes.append(mensaje.model_dump(exclude_none=True))
        if not mensaje.tool_calls:
            return mensaje.content
        for llamada in mensaje.tool_calls:
            try:
                funcion = {"consultar_sql": consultar_sql, "buscar_texto": buscar_texto}[llamada.function.name]
                resultado = funcion(**json.loads(llamada.function.arguments))
            except Exception as e:  # se le devuelve a la IA para que corrija la consulta
                resultado = f"Error: {e}"
            mensajes.append({"role": "tool", "tool_call_id": llamada.id, "content": resultado})
    return "No llegué a una respuesta. Probá con una pregunta más concreta."


def main():
    cn = conectar(config.BASE_IA)
    esquema = "\n".join(f"{tabla}({columnas})" for tabla, columnas in cn.execute(SQL_ESQUEMA))
    sistema = {"role": "system", "content": SISTEMA.format(esquema=esquema, atributos=nombres_atributos(cn))}
    while pregunta := input("\nPregunta (Enter para salir): ").strip():
        print("\n" + responder([sistema, {"role": "user", "content": pregunta}]))


if __name__ == "__main__":
    main()
