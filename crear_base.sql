:setvar Regyos RegyosDemo
-- Regyos: nombre de la base de Regyos. Tiene que estar en este mismo servidor

-- CI_AI: las búsquedas ignoran mayúsculas y acentos
CREATE DATABASE RegyosIA_Demo COLLATE Modern_Spanish_CI_AI;
GO
USE RegyosIA_Demo;
GO
-- CreatedOn, CreatedBy, LastModifiedOn y LastModifiedBy: mismos tipos que en Regyos
CREATE TABLE dbo.Document (
    DocumentID      int IDENTITY PRIMARY KEY,
    FileID          varchar(50)   NOT NULL,         -- dbo.File.FileID en Regyos
    FolderName      nvarchar(50)  NULL,
    FileName        nvarchar(300) NOT NULL,
    ZipEntryName    nvarchar(1000) NULL,            -- si FileName es un zip, el documento de adentro, con su ruta
    Status          varchar(20)   NOT NULL,         -- ok, no_text, unsupported, error
    StatusDetail    nvarchar(500) NULL,
    PageCount       int           NULL,
    LoadSeconds     int           NULL,
    ExtractedOn     datetimeoffset NULL,            -- cuándo la IA extrajo sus datos; NULL si todavía no
    InputTokens     int           NULL,             -- gastados en esa extracción
    OutputTokens    int           NULL,
    ExtractionSeconds int         NULL,
    CreatedOn       datetimeoffset NULL DEFAULT SYSDATETIMEOFFSET(),
    CreatedBy       varchar(200)   NULL DEFAULT 'RegyosIA_Demo',
    LastModifiedOn  datetimeoffset NULL,
    LastModifiedBy  varchar(200)   NULL
);

-- A qué procesos y productos de Regyos corresponde el documento. Puede haber varios
CREATE TABLE dbo.DocumentLink (
    DocumentLinkID         int IDENTITY PRIMARY KEY,
    DocumentID             int NOT NULL REFERENCES dbo.Document ON DELETE CASCADE,
    ProcessID              varchar(50)   NULL,
    ProcessName            nvarchar(300) NULL,
    ProcessTypeName        nvarchar(100) NULL,
    ProductID              varchar(50)   NULL,
    ProductName            nvarchar(300) NULL,
    ProductCategoryName    nvarchar(200) NULL,
    ProductSubCategoryName nvarchar(200) NULL,
    DocumentTypeName       nvarchar(200) NULL,
    CountryName            nvarchar(100) NULL,
    CompanyName            nvarchar(200) NULL,
    ExpirationDate         date          NULL,
    CreatedOn              datetimeoffset NULL DEFAULT SYSDATETIMEOFFSET(),
    CreatedBy              varchar(200)   NULL DEFAULT 'RegyosIA_Demo',
    LastModifiedOn         datetimeoffset NULL,
    LastModifiedBy         varchar(200)   NULL
);

-- Datos puntuales que la IA leyó en el documento
CREATE TABLE dbo.DocumentAttribute (
    DocumentAttributeID int IDENTITY PRIMARY KEY,
    DocumentID          int NOT NULL REFERENCES dbo.Document ON DELETE CASCADE,
    AttributeName       varchar(50)    NOT NULL,    -- los de config.py más los que agrega la IA
    AttributeValue      nvarchar(1000) NOT NULL,
    NumericValue        decimal(18, 4) NULL,
    Unit                nvarchar(50)   NULL,
    PageNumber          int            NULL,
    Quote               nvarchar(1000) NULL,        -- frase textual del documento
    CreatedOn           datetimeoffset NULL DEFAULT SYSDATETIMEOFFSET(),
    CreatedBy           varchar(200)   NULL DEFAULT 'RegyosIA_Demo',
    LastModifiedOn      datetimeoffset NULL,
    LastModifiedBy      varchar(200)   NULL
);

-- Texto completo del documento, en fragmentos, con su vector
CREATE TABLE dbo.DocumentChunk (
    DocumentChunkID int IDENTITY PRIMARY KEY,
    DocumentID      int NOT NULL REFERENCES dbo.Document ON DELETE CASCADE,
    PageNumber      int           NULL,
    ChunkText       nvarchar(max) NOT NULL,
    Embedding       vector(1024)  NOT NULL,
    CreatedOn       datetimeoffset NULL DEFAULT SYSDATETIMEOFFSET(),
    CreatedBy       varchar(200)   NULL DEFAULT 'RegyosIA_Demo',
    LastModifiedOn  datetimeoffset NULL,
    LastModifiedBy  varchar(200)   NULL
);

CREATE INDEX IX_Document_FileID ON dbo.Document (FileID);
CREATE INDEX IX_DocumentLink_DocumentID ON dbo.DocumentLink (DocumentID);
CREATE INDEX IX_DocumentAttribute_AttributeName ON dbo.DocumentAttribute (AttributeName, DocumentID);
CREATE INDEX IX_DocumentChunk_DocumentID ON dbo.DocumentChunk (DocumentID);
GO

-- Vistas sobre Regyos: leen los datos en vivo, no los copian. Source dice si el dato está cargado en el
-- producto o en el producto dentro de un proceso (en ese caso, con su ProcessID)
-- Procesos (trámites), sin los borrados
CREATE VIEW dbo.vProcess AS
SELECT z.ProcessID COLLATE DATABASE_DEFAULT AS ProcessID,
    z.ProcessNumber,
    z.ProcessName COLLATE DATABASE_DEFAULT AS ProcessName,
    z.ProcessDescription COLLATE DATABASE_DEFAULT AS ProcessDescription,
    pt.ProcessTypeName COLLATE DATABASE_DEFAULT AS ProcessTypeName,
    c.CountryName COLLATE DATABASE_DEFAULT AS CountryName,
    ps.ProcessStatusName COLLATE DATABASE_DEFAULT AS ProcessStatusName,
    ts.TrackingStatusName COLLATE DATABASE_DEFAULT AS TrackingStatusName,
    cs.ContinuanceStatusName COLLATE DATABASE_DEFAULT AS ContinuanceStatusName,
    e.CompanyName COLLATE DATABASE_DEFAULT AS CompanyName,
    ia.CompanyName COLLATE DATABASE_DEFAULT AS IssuingAuthorityName,
    ro.CompanyName COLLATE DATABASE_DEFAULT AS RegistrationOwnerName,
    tr.CompanyName COLLATE DATABASE_DEFAULT AS CompanyTraderName,
    ag.CompanyName COLLATE DATABASE_DEFAULT AS CompanyAgentName,
    k.ProductCategoryName COLLATE DATABASE_DEFAULT AS ProductCategoryName,
    sk.ProductSubCategoryName COLLATE DATABASE_DEFAULT AS ProductSubCategoryName,
    sc.ProductSubClassName COLLATE DATABASE_DEFAULT AS ProductSubClassName,
    oc.CountryName COLLATE DATABASE_DEFAULT AS ProductCountryName,
    m.ProcessModelName COLLATE DATABASE_DEFAULT AS ProcessModelName,
    mc.ProcessModelClassName COLLATE DATABASE_DEFAULT AS ProcessModelClassName,
    ba.BatchName COLLATE DATABASE_DEFAULT AS BatchName,
    fy.FiscalYearName COLLATE DATABASE_DEFAULT AS FiscalYearName,
    pc.PaymentConditionName COLLATE DATABASE_DEFAULT AS PaymentConditionName,
    z.ProcessDate,
    z.SentDate,
    z.RequiredDate,
    z.SubmissionCode COLLATE DATABASE_DEFAULT AS SubmissionCode,
    z.SubmissionDate,
    z.AdmissionCode COLLATE DATABASE_DEFAULT AS AdmissionCode,
    z.AdmissionDate,
    z.DispatchCode COLLATE DATABASE_DEFAULT AS DispatchCode,
    z.DispatchDate,
    z.RegistrationCode COLLATE DATABASE_DEFAULT AS RegistrationCode,
    z.RegistrationDate,
    z.RegistrationDueDate,
    z.RecordCode COLLATE DATABASE_DEFAULT AS RecordCode,
    z.ProvisionCode COLLATE DATABASE_DEFAULT AS ProvisionCode,
    z.MarkCode COLLATE DATABASE_DEFAULT AS MarkCode,
    z.EstimatedDuration,
    z.InitialDueDate,
    z.UpdatedDueDate,
    z.FinishedOn,
    z.SourceProcessID COLLATE DATABASE_DEFAULT AS SourceProcessID,
    z.RegistrationProcessID COLLATE DATABASE_DEFAULT AS RegistrationProcessID,
    z.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.Process z
LEFT JOIN [$(Regyos)].dbo.ProcessType pt ON pt.ProcessTypeID = z.ProcessTypeID
LEFT JOIN [$(Regyos)].dbo.Country c ON c.CountryID = z.CountryID
LEFT JOIN [$(Regyos)].dbo.ProcessStatus ps ON ps.ProcessStatusID = z.ProcessStatusID
LEFT JOIN [$(Regyos)].dbo.TrackingStatus ts ON ts.TrackingStatusID = z.TrackingStatusID
LEFT JOIN [$(Regyos)].dbo.ContinuanceStatus cs ON cs.ContinuanceStatusID = z.ContinuanceStatusID
LEFT JOIN [$(Regyos)].dbo.Company e ON e.CompanyID = z.CompanyID
LEFT JOIN [$(Regyos)].dbo.Company ia ON ia.CompanyID = z.IssuingAuthorityID
LEFT JOIN [$(Regyos)].dbo.Company ro ON ro.CompanyID = z.RegistrationOwnerID
LEFT JOIN [$(Regyos)].dbo.Company tr ON tr.CompanyID = z.CompanyTraderID
LEFT JOIN [$(Regyos)].dbo.Company ag ON ag.CompanyID = z.CompanyAgentID
LEFT JOIN [$(Regyos)].dbo.ProductCategory k ON k.ProductCategoryID = z.ProductCategoryID
LEFT JOIN [$(Regyos)].dbo.ProductSubCategory sk ON sk.ProductSubCategoryID = z.ProductSubCategoryID
LEFT JOIN [$(Regyos)].dbo.ProductSubClass sc ON sc.ProductSubClassID = z.ProductSubClassID
LEFT JOIN [$(Regyos)].dbo.Country oc ON oc.CountryID = z.ProductCountryID
LEFT JOIN [$(Regyos)].dbo.ProcessModel m ON m.ProcessModelID = z.ProcessModelID
LEFT JOIN [$(Regyos)].dbo.ProcessModelClass mc ON mc.ProcessModelClassID = z.ProcessModelClassID
LEFT JOIN [$(Regyos)].dbo.Batch ba ON ba.BatchID = z.BatchID
LEFT JOIN [$(Regyos)].dbo.FiscalYear fy ON fy.FiscalYearID = z.FiscalYearID
LEFT JOIN [$(Regyos)].dbo.PaymentCondition pc ON pc.PaymentConditionID = z.PaymentConditionID
WHERE z.DeletedOn IS NULL;
GO
-- Productos
CREATE VIEW dbo.vProduct AS
SELECT p.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    p.ProductName COLLATE DATABASE_DEFAULT AS ProductName,
    p.ProductDescription COLLATE DATABASE_DEFAULT AS ProductDescription,
    p.ProductCode COLLATE DATABASE_DEFAULT AS ProductCode,
    e.CompanyName COLLATE DATABASE_DEFAULT AS CompanyName,
    mf.CompanyName COLLATE DATABASE_DEFAULT AS ManufacturerName,
    tr.CompanyName COLLATE DATABASE_DEFAULT AS TraderName,
    b.ProductBrandName COLLATE DATABASE_DEFAULT AS ProductBrandName,
    fa.ProductFamilyName COLLATE DATABASE_DEFAULT AS ProductFamilyName,
    li.ProductLineName COLLATE DATABASE_DEFAULT AS ProductLineName,
    st.ProductStatusName COLLATE DATABASE_DEFAULT AS ProductStatusName,
    c.CountryName COLLATE DATABASE_DEFAULT AS CountryName,
    k.ProductCategoryName COLLATE DATABASE_DEFAULT AS ProductCategoryName,
    sk.ProductSubCategoryName COLLATE DATABASE_DEFAULT AS ProductSubCategoryName,
    sc.ProductSubClassName COLLATE DATABASE_DEFAULT AS ProductSubClassName,
    p.ATCCode COLLATE DATABASE_DEFAULT AS ATCCode,
    df.DosageFormName COLLATE DATABASE_DEFAULT AS DosageFormName,
    ar.AdministrationRouteName COLLATE DATABASE_DEFAULT AS AdministrationRouteName,
    so.StoringConditionName COLLATE DATABASE_DEFAULT AS StoringConditionName,
    p.StoringConditionText COLLATE DATABASE_DEFAULT AS StoringConditionText,
    op.StoringConditionName COLLATE DATABASE_DEFAULT AS OpenedConditionName,
    p.ShelfLife,
    p.ShelfLifeOpened,
    p.ShelfLifeText COLLATE DATABASE_DEFAULT AS ShelfLifeText,
    p.Indications COLLATE DATABASE_DEFAULT AS Indications,
    p.TherapeuticActions COLLATE DATABASE_DEFAULT AS TherapeuticActions,
    p.IngredientTotalQuantity,
    p.IngredientTotalDescription COLLATE DATABASE_DEFAULT AS IngredientTotalDescription,
    p.IngredientRemarks COLLATE DATABASE_DEFAULT AS IngredientRemarks,
    p.UsePlacebo,
    p.PlaceboTotalQuantity,
    p.PlaceboTotalDescription COLLATE DATABASE_DEFAULT AS PlaceboTotalDescription,
    p.PlaceboRemarks COLLATE DATABASE_DEFAULT AS PlaceboRemarks,
    p.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.Product p
LEFT JOIN [$(Regyos)].dbo.Company e ON e.CompanyID = p.CompanyID
LEFT JOIN [$(Regyos)].dbo.Company mf ON mf.CompanyID = p.ManufacturerID
LEFT JOIN [$(Regyos)].dbo.Company tr ON tr.CompanyID = p.TraderID
LEFT JOIN [$(Regyos)].dbo.ProductBrand b ON b.ProductBrandID = p.ProductBrandID
LEFT JOIN [$(Regyos)].dbo.ProductFamily fa ON fa.ProductFamilyID = p.ProductFamilyID
LEFT JOIN [$(Regyos)].dbo.ProductLine li ON li.ProductLineID = p.ProductLineID
LEFT JOIN [$(Regyos)].dbo.ProductStatus st ON st.ProductStatusID = p.ProductStatusID
LEFT JOIN [$(Regyos)].dbo.Country c ON c.CountryID = p.CountryID
LEFT JOIN [$(Regyos)].dbo.ProductCategory k ON k.ProductCategoryID = p.ProductCategoryID
LEFT JOIN [$(Regyos)].dbo.ProductSubCategory sk ON sk.ProductSubCategoryID = p.ProductSubCategoryID
LEFT JOIN [$(Regyos)].dbo.ProductSubClass sc ON sc.ProductSubClassID = p.ProductSubClassID
LEFT JOIN [$(Regyos)].dbo.DosageForm df ON df.DosageFormID = p.DosageFormID
LEFT JOIN [$(Regyos)].dbo.AdministrationRoute ar ON ar.AdministrationRouteID = p.AdministrationRouteID
LEFT JOIN [$(Regyos)].dbo.StoringCondition so ON so.StoringConditionID = p.StoringConditionID
LEFT JOIN [$(Regyos)].dbo.StoringCondition op ON op.StoringConditionID = p.OpenedConditionID
WHERE p.DeletedOn IS NULL;
GO
-- Productos tal como se declararon en cada proceso
CREATE VIEW dbo.vProcessProduct AS
SELECT a.ProcessID COLLATE DATABASE_DEFAULT AS ProcessID,
    a.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    a.ProductName COLLATE DATABASE_DEFAULT AS ProductName,
    a.ProductDescription COLLATE DATABASE_DEFAULT AS ProductDescription,
    a.PrescriptionName COLLATE DATABASE_DEFAULT AS PrescriptionName,
    a.DosageFormName COLLATE DATABASE_DEFAULT AS DosageFormName,
    a.AdministrationRoute COLLATE DATABASE_DEFAULT AS AdministrationRouteName,
    a.StoringConditionName COLLATE DATABASE_DEFAULT AS StoringConditionName,
    a.OpenedConditionName COLLATE DATABASE_DEFAULT AS OpenedConditionName,
    a.ShelfLife,
    a.ShelfLifeText COLLATE DATABASE_DEFAULT AS ShelfLifeText,
    a.Indications COLLATE DATABASE_DEFAULT AS Indications,
    a.TherapeuticActions COLLATE DATABASE_DEFAULT AS TherapeuticActions,
    pv.ProvisioningTypeName COLLATE DATABASE_DEFAULT AS ProvisioningTypeName,
    a.IngredientTotalQuantity,
    a.IngredientTotalDescription COLLATE DATABASE_DEFAULT AS IngredientTotalDescription,
    a.IngredientRemarks COLLATE DATABASE_DEFAULT AS IngredientRemarks,
    a.UsePlacebo,
    a.PlaceboTotalQuantity,
    a.PlaceboTotalDescription COLLATE DATABASE_DEFAULT AS PlaceboTotalDescription,
    a.PlaceboRemarks COLLATE DATABASE_DEFAULT AS PlaceboRemarks
FROM [$(Regyos)].dbo.ProcessProduct a
JOIN [$(Regyos)].dbo.Process z ON z.ProcessID = a.ProcessID
LEFT JOIN [$(Regyos)].dbo.ProvisioningType pv ON pv.ProvisioningTypeID = a.ProvisioningTypeID
WHERE z.DeletedOn IS NULL;
GO
-- Composición
CREATE VIEW dbo.vProductIngredient AS
SELECT 'product' AS Source,
    x.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    CAST(NULL AS varchar(50)) COLLATE DATABASE_DEFAULT AS ProcessID,
    COALESCE(NULLIF(x.IngredientText, '') COLLATE DATABASE_DEFAULT, n.IngredientName COLLATE DATABASE_DEFAULT) AS IngredientName,
    it.IngredientTypeName COLLATE DATABASE_DEFAULT AS IngredientTypeName,
    x.Quantity,
    x.UnitDescription COLLATE DATABASE_DEFAULT AS UnitDescription,
    x.IsPlacebo,
    x.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.ProductIngredient x
LEFT JOIN [$(Regyos)].dbo.Ingredient n ON n.IngredientID = x.IngredientID
LEFT JOIN [$(Regyos)].dbo.IngredientType it ON it.IngredientTypeID = x.IngredientTypeID
UNION ALL
SELECT 'process' AS Source,
    x.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    x.ProcessID COLLATE DATABASE_DEFAULT AS ProcessID,
    COALESCE(NULLIF(x.DeclaredIngredientName, '') COLLATE DATABASE_DEFAULT, n.IngredientName COLLATE DATABASE_DEFAULT) AS IngredientName,
    it.IngredientTypeName COLLATE DATABASE_DEFAULT AS IngredientTypeName,
    x.Quantity,
    x.UnitDescription COLLATE DATABASE_DEFAULT AS UnitDescription,
    x.IsPlacebo,
    x.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.ProcessProductIngredient x
JOIN [$(Regyos)].dbo.Process z ON z.ProcessID = x.ProcessID AND z.DeletedOn IS NULL
LEFT JOIN [$(Regyos)].dbo.Ingredient n ON n.IngredientID = x.IngredientID
LEFT JOIN [$(Regyos)].dbo.IngredientType it ON it.IngredientTypeID = x.IngredientTypeID;
GO
-- Presentaciones
CREATE VIEW dbo.vProductPresentation AS
SELECT 'product' AS Source,
    x.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    CAST(NULL AS varchar(50)) COLLATE DATABASE_DEFAULT AS ProcessID,
    x.ProductPresentationName COLLATE DATABASE_DEFAULT AS ProductPresentationName,
    x.ProductPresentationCode COLLATE DATABASE_DEFAULT AS ProductPresentationCode,
    pc.ProductPresentationClassName COLLATE DATABASE_DEFAULT AS ProductPresentationClassName,
    pk.PackagingName COLLATE DATABASE_DEFAULT AS PackagingDescription,
    x.ContentDescription COLLATE DATABASE_DEFAULT AS ContentDescription,
    x.UnitContent,
    um.UnitOfMeasureName COLLATE DATABASE_DEFAULT AS UnitOfMeasureName,
    x.UnitsPerContainer,
    x.PresentationShelfLifeText COLLATE DATABASE_DEFAULT AS PresentationShelfLifeText,
    x.UnitBarCode COLLATE DATABASE_DEFAULT AS UnitBarCode,
    x.BoxBarCode COLLATE DATABASE_DEFAULT AS BoxBarCode,
    x.Accessories COLLATE DATABASE_DEFAULT AS Accessories,
    x.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.ProductPresentation x
LEFT JOIN [$(Regyos)].dbo.UnitOfMeasure um ON um.UnitOfMeasureID = x.UnitOfMeasureID
LEFT JOIN [$(Regyos)].dbo.ProductPresentationClass pc ON pc.ProductPresentationClassID = x.ProductPresentationClassID
LEFT JOIN [$(Regyos)].dbo.Packaging pk ON pk.PackagingID = x.PackagingID
WHERE x.Active = 1
UNION ALL
SELECT 'process' AS Source,
    x.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    x.ProcessID COLLATE DATABASE_DEFAULT AS ProcessID,
    x.ProductPresentationName COLLATE DATABASE_DEFAULT AS ProductPresentationName,
    x.ProductPresentationCode COLLATE DATABASE_DEFAULT AS ProductPresentationCode,
    x.ProductPresentationClassName COLLATE DATABASE_DEFAULT AS ProductPresentationClassName,
    x.PackagingDescription COLLATE DATABASE_DEFAULT AS PackagingDescription,
    x.ContentDescription COLLATE DATABASE_DEFAULT AS ContentDescription,
    NULL AS UnitContent,
    NULL AS UnitOfMeasureName,
    NULL AS UnitsPerContainer,
    x.PresentationShelfLifeText COLLATE DATABASE_DEFAULT AS PresentationShelfLifeText,
    x.UnitBarCode COLLATE DATABASE_DEFAULT AS UnitBarCode,
    x.BoxBarCode COLLATE DATABASE_DEFAULT AS BoxBarCode,
    x.Accessories COLLATE DATABASE_DEFAULT AS Accessories,
    NULL AS Remarks
FROM [$(Regyos)].dbo.ProcessProductPresentation x
JOIN [$(Regyos)].dbo.Process z ON z.ProcessID = x.ProcessID AND z.DeletedOn IS NULL;
GO
-- Empresas de cada producto y su rol: fabricante, acondicionador, titular
CREATE VIEW dbo.vProductCompany AS
SELECT 'product' AS Source,
    x.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    CAST(NULL AS varchar(50)) COLLATE DATABASE_DEFAULT AS ProcessID,
    ro.PartnershipName COLLATE DATABASE_DEFAULT AS PartnershipName,
    e.CompanyName COLLATE DATABASE_DEFAULT AS CompanyName,
    pl.CompanyPlantName COLLATE DATABASE_DEFAULT AS CompanyPlantName,
    x.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.ProductCompanyPartnership x
LEFT JOIN [$(Regyos)].dbo.Partnership ro ON ro.PartnershipID = x.PartnershipID
LEFT JOIN [$(Regyos)].dbo.Company e ON e.CompanyID = x.CompanyID
LEFT JOIN [$(Regyos)].dbo.CompanyPlant pl ON pl.CompanyPlantID = x.CompanyPlantID
WHERE x.Active = 1
UNION ALL
SELECT 'process' AS Source,
    x.ProductID COLLATE DATABASE_DEFAULT AS ProductID,
    x.ProcessID COLLATE DATABASE_DEFAULT AS ProcessID,
    ro.PartnershipName COLLATE DATABASE_DEFAULT AS PartnershipName,
    e.CompanyName COLLATE DATABASE_DEFAULT AS CompanyName,
    pl.CompanyPlantName COLLATE DATABASE_DEFAULT AS CompanyPlantName,
    x.Remarks COLLATE DATABASE_DEFAULT AS Remarks
FROM [$(Regyos)].dbo.ProcessCompanyPartnership x
JOIN [$(Regyos)].dbo.Process z ON z.ProcessID = x.ProcessID AND z.DeletedOn IS NULL
LEFT JOIN [$(Regyos)].dbo.Partnership ro ON ro.PartnershipID = x.PartnershipID
LEFT JOIN [$(Regyos)].dbo.Company e ON e.CompanyID = x.CompanyID
LEFT JOIN [$(Regyos)].dbo.CompanyPlant pl ON pl.CompanyPlantID = x.CompanyPlantID
WHERE x.Active = 1;
GO

-- Usuario de solo lectura con el que consulta la IA. Está deshabilitado: nadie puede iniciar sesión con él
IF SUSER_ID('demo_reader') IS NULL
BEGIN
    DECLARE @clave varchar(100) = CONVERT(varchar(36), NEWID()) + CONVERT(varchar(36), NEWID());
    EXEC ('CREATE LOGIN demo_reader WITH PASSWORD = ''' + @clave + '''');
    ALTER LOGIN demo_reader DISABLE;
END
CREATE USER demo_reader FOR LOGIN demo_reader;
ALTER ROLE db_datareader ADD MEMBER demo_reader;
GO

-- En Regyos solo puede leer las tablas que usan las vistas
USE [$(Regyos)];
GO
IF USER_ID('demo_reader') IS NULL CREATE USER demo_reader FOR LOGIN demo_reader;
GRANT SELECT ON dbo.AdministrationRoute TO demo_reader;
GRANT SELECT ON dbo.Batch TO demo_reader;
GRANT SELECT ON dbo.Company TO demo_reader;
GRANT SELECT ON dbo.CompanyPlant TO demo_reader;
GRANT SELECT ON dbo.ContinuanceStatus TO demo_reader;
GRANT SELECT ON dbo.Country TO demo_reader;
GRANT SELECT ON dbo.DosageForm TO demo_reader;
GRANT SELECT ON dbo.FiscalYear TO demo_reader;
GRANT SELECT ON dbo.Ingredient TO demo_reader;
GRANT SELECT ON dbo.IngredientType TO demo_reader;
GRANT SELECT ON dbo.Packaging TO demo_reader;
GRANT SELECT ON dbo.Partnership TO demo_reader;
GRANT SELECT ON dbo.PaymentCondition TO demo_reader;
GRANT SELECT ON dbo.Process TO demo_reader;
GRANT SELECT ON dbo.ProcessCompanyPartnership TO demo_reader;
GRANT SELECT ON dbo.ProcessModel TO demo_reader;
GRANT SELECT ON dbo.ProcessModelClass TO demo_reader;
GRANT SELECT ON dbo.ProcessProduct TO demo_reader;
GRANT SELECT ON dbo.ProcessProductIngredient TO demo_reader;
GRANT SELECT ON dbo.ProcessProductPresentation TO demo_reader;
GRANT SELECT ON dbo.ProcessStatus TO demo_reader;
GRANT SELECT ON dbo.ProcessType TO demo_reader;
GRANT SELECT ON dbo.Product TO demo_reader;
GRANT SELECT ON dbo.ProductBrand TO demo_reader;
GRANT SELECT ON dbo.ProductCategory TO demo_reader;
GRANT SELECT ON dbo.ProductCompanyPartnership TO demo_reader;
GRANT SELECT ON dbo.ProductFamily TO demo_reader;
GRANT SELECT ON dbo.ProductIngredient TO demo_reader;
GRANT SELECT ON dbo.ProductLine TO demo_reader;
GRANT SELECT ON dbo.ProductPresentation TO demo_reader;
GRANT SELECT ON dbo.ProductPresentationClass TO demo_reader;
GRANT SELECT ON dbo.ProductStatus TO demo_reader;
GRANT SELECT ON dbo.ProductSubCategory TO demo_reader;
GRANT SELECT ON dbo.ProductSubClass TO demo_reader;
GRANT SELECT ON dbo.ProvisioningType TO demo_reader;
GRANT SELECT ON dbo.StoringCondition TO demo_reader;
GRANT SELECT ON dbo.TrackingStatus TO demo_reader;
GRANT SELECT ON dbo.UnitOfMeasure TO demo_reader;
GO
