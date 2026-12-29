-- Restaura la demo ya vectorizada en otra PC con SQL Server 2025. Desde la carpeta que tiene este archivo:
--   sqlcmd -S "localhost\SQL2025" -E -b -f 65001 -i restaurar.sql
-- Antes, poner abajo la carpeta donde están los .bak. Tiene que ser una que SQL Server pueda leer:
-- no usar Descargas ni el Escritorio.
:setvar Carpeta "C:\Proyectos\regyos-ia-demo\respaldo"

IF DB_ID('RegyosDemo') IS NOT NULL OR DB_ID('RegyosIA_Demo') IS NOT NULL
    THROW 50000, 'Ya existe RegyosDemo o RegyosIA_Demo en este servidor. No se cambió nada.', 1;
GO
DECLARE @datos nvarchar(400) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS nvarchar(400));
DECLARE @sql nvarchar(max) = N'
RESTORE DATABASE RegyosDemo FROM DISK = N''$(Carpeta)\RegyosDemo.bak'' WITH
    MOVE ''RegyosDemo'' TO N''' + @datos + N'RegyosDemo.mdf'',
    MOVE ''RegyosDemo_log'' TO N''' + @datos + N'RegyosDemo_log.ldf'';
RESTORE DATABASE RegyosIA_Demo FROM DISK = N''$(Carpeta)\RegyosIA_Demo.bak'' WITH
    MOVE ''RegyosIA_Demo'' TO N''' + @datos + N'RegyosIA_Demo.mdf'',
    MOVE ''RegyosIA_Demo_log'' TO N''' + @datos + N'RegyosIA_Demo_log.ldf'';';
EXEC (@sql);
GO
-- El usuario con el que consulta la IA no viaja en el respaldo: se crea (deshabilitado) y se vuelve a enlazar
IF SUSER_ID('demo_reader') IS NULL
BEGIN
    DECLARE @clave varchar(100) = CONVERT(varchar(36), NEWID()) + CONVERT(varchar(36), NEWID());
    EXEC ('CREATE LOGIN demo_reader WITH PASSWORD = ''' + @clave + '''');
    ALTER LOGIN demo_reader DISABLE;
END
GO
USE RegyosDemo;
ALTER USER demo_reader WITH LOGIN = demo_reader;
GO
USE RegyosIA_Demo;
ALTER USER demo_reader WITH LOGIN = demo_reader;
GO
SELECT COUNT(*) AS documentos, (SELECT COUNT(*) FROM dbo.DocumentChunk) AS fragmentos FROM dbo.Document;
GO
