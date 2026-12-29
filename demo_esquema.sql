-- Estructura (sin datos) de las tablas de Regyos que usan los scripts. La usa demo.py
CREATE TABLE dbo.[AdministrationRoute] (
    [AdministrationRouteID] varchar(36) NULL,
    [AdministrationRouteName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Batch] (
    [BatchID] varchar(36) NULL,
    [BatchName] varchar(200) NULL,
    [CompanyID] varchar(36) NULL,
    [Active] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [TeamID] varchar(36) NULL,
    [RowVisibilityID] varchar(36) NULL
);
CREATE TABLE dbo.[Company] (
    [CompanyID] varchar(36) NULL,
    [CompanyName] varchar(200) NULL,
    [UserLevelID] smallint NULL,
    [CountryID] varchar(36) NULL,
    [Address] varchar(300) NULL,
    [Telephone] varchar(100) NULL,
    [TaxCode] varchar(100) NULL,
    [Email] varchar(300) NULL,
    [Comments] varchar(800) NULL,
    [ReferenceCode] varchar(100) NULL,
    [Active] bit NULL,
    [UserID] varchar(36) NULL,
    [CompanyJSON] nvarchar(max) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [TeamID] varchar(36) NULL,
    [RowVisibilityID] varchar(36) NULL
);
CREATE TABLE dbo.[CompanyFile] (
    [CompanyFileID] varchar(36) NULL,
    [CompanyID] varchar(36) NULL,
    [FileID] varchar(36) NULL,
    [DocumentTypeID] varchar(36) NULL,
    [DocumentStatusID] varchar(36) NULL,
    [Remarks] varchar(max) NULL,
    [ExpirationDate] date NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[CompanyPlant] (
    [CompanyPlantID] varchar(36) NULL,
    [CompanyPlantName] varchar(200) NULL,
    [CompanyID] varchar(36) NULL,
    [ReferenceCode] varchar(100) NULL,
    [Active] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ContinuanceStatus] (
    [ContinuanceStatusID] varchar(36) NULL,
    [ContinuanceStatusName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Country] (
    [CountryID] varchar(36) NULL,
    [CountryName] varchar(200) NULL,
    [CountryGroupCode] varchar(100) NULL,
    [AllowProcess] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[DocumentType] (
    [DocumentTypeID] varchar(36) NULL,
    [DocumentTypeName] varchar(max) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[DosageForm] (
    [DosageFormID] varchar(36) NULL,
    [DosageFormName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[File] (
    [FileID] varchar(36) NULL,
    [FileName] varchar(500) NULL,
    [FolderName] varchar(500) NULL,
    [FileDate] datetimeoffset NULL,
    [FileSize] int NULL,
    [FileHash] varchar(250) NULL,
    [LocalFileSize] int NULL,
    [LocalFileHash] varchar(250) NULL,
    [MD5] varchar(250) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [RemoteFileSize] int NULL
);
CREATE TABLE dbo.[FiscalYear] (
    [FiscalYearID] varchar(36) NULL,
    [FiscalYearName] varchar(200) NULL,
    [StartDate] date NULL,
    [EndDate] date NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Ingredient] (
    [IngredientID] varchar(36) NULL,
    [IngredientName] varchar(200) NULL,
    [IngredientTypeID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[IngredientType] (
    [IngredientTypeID] varchar(36) NULL,
    [IngredientTypeName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Packaging] (
    [PackagingID] varchar(36) NULL,
    [PackagingName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Partnership] (
    [PartnershipID] varchar(36) NULL,
    [PartnershipName] varchar(200) NULL,
    [UserLevelID] smallint NULL,
    [HasPlant] bit NULL,
    [ShowInProductGrid] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[PaymentCondition] (
    [PaymentConditionID] varchar(36) NULL,
    [PaymentConditionName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Process] (
    [ProcessID] varchar(36) NULL,
    [ProcessName] varchar(200) NULL,
    [ProcessDescription] varchar(1000) NULL,
    [ProcessNumber] int NULL,
    [ProcessDate] date NULL,
    [SentDate] date NULL,
    [ProcessStatusID] varchar(36) NULL,
    [TrackingStatusID] varchar(36) NULL,
    [ProcessTypeID] varchar(36) NULL,
    [CompanyID] varchar(36) NULL,
    [CountryID] varchar(36) NULL,
    [BatchID] varchar(36) NULL,
    [ProductCategoryID] varchar(36) NULL,
    [ProductSubCategoryID] varchar(36) NULL,
    [ProductSubClassID] varchar(36) NULL,
    [IssuingAuthorityID] varchar(36) NULL,
    [WorkflowID] varchar(36) NULL,
    [WorkflowJSON] varchar(max) NULL,
    [ExpenseID] varchar(36) NULL,
    [PaymentConditionID] varchar(36) NULL,
    [Remarks] varchar(max) NULL,
    [FinishedOn] datetimeoffset NULL,
    [FinishedBy] varchar(36) NULL,
    [SubmissionCode] varchar(200) NULL,
    [SubmissionDate] date NULL,
    [RegistrationCode] varchar(200) NULL,
    [RegistrationDate] date NULL,
    [RegistrationDueDate] date NULL,
    [RecordCode] varchar(200) NULL,
    [ProvisionCode] varchar(200) NULL,
    [ProductCountryID] varchar(36) NULL,
    [UserID] varchar(36) NULL,
    [RegistrationOwnerID] varchar(36) NULL,
    [MarkCode] varchar(36) NULL,
    [RequiredDate] date NULL,
    [EstimatedDuration] smallint NULL,
    [InitialDueDate] date NULL,
    [UpdatedDueDate] date NULL,
    [ContinuanceStatusID] varchar(36) NULL,
    [SourceProcessID] varchar(36) NULL,
    [RegistrationProcessID] varchar(36) NULL,
    [CompanyTraderID] varchar(36) NULL,
    [CompanyAgentID] varchar(36) NULL,
    [ProcessModelID] varchar(36) NULL,
    [ProcessModelClassID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [DeletedOn] datetimeoffset NULL,
    [TeamID] varchar(36) NULL,
    [RowVisibilityID] varchar(36) NULL,
    [DispatchDate] date NULL,
    [DispatchCode] varchar(200) NULL,
    [AdmissionDate] date NULL,
    [AdmissionCode] varchar(200) NULL,
    [FiscalYearID] varchar(36) NULL
);
CREATE TABLE dbo.[ProcessCompanyPartnership] (
    [ProcessCompanyPartnershipID] varchar(36) NULL,
    [Active] bit NULL,
    [ProductCompanyPartnershipID] varchar(36) NULL,
    [ProcessID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [PartnershipID] varchar(36) NULL,
    [CompanyID] varchar(36) NULL,
    [CompanyPlantID] varchar(36) NULL,
    [Remarks] varchar(509) NULL,
    [DisplayOrder] int NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProcessModel] (
    [ProcessModelID] varchar(36) NULL,
    [ProcessModelName] varchar(200) NULL,
    [Active] bit NULL,
    [DocumentSchema] bit NULL,
    [ProcessSchema] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [TeamID] varchar(36) NULL,
    [RowVisibilityID] varchar(36) NULL
);
CREATE TABLE dbo.[ProcessModelClass] (
    [ProcessModelClassID] varchar(36) NULL,
    [ProcessModelClassName] varchar(500) NULL,
    [ProcessModelID] varchar(36) NULL,
    [ProcessTypeID] varchar(36) NULL,
    [ProductCategoryID] varchar(36) NULL,
    [ProductSubCategoryID] varchar(36) NULL,
    [AllProductSubClass] bit NULL,
    [WorkflowID] varchar(36) NULL,
    [CurrencyID] varchar(36) NULL,
    [ProcessCost] decimal(18,2) NULL,
    [ProcessDurationDays] smallint NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProcessProduct] (
    [ProcessProductID] varchar(36) NULL,
    [ProcessID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [ProductName] varchar(4000) NULL,
    [ProductDescription] varchar(8000) NULL,
    [PrescriptionName] varchar(4000) NULL,
    [ShelfLife] int NULL,
    [ShelfLifeText] varchar(500) NULL,
    [OpenedConditionName] varchar(500) NULL,
    [StoringConditionName] varchar(500) NULL,
    [AdministrationRoute] varchar(500) NULL,
    [Indications] varchar(8000) NULL,
    [ProvisioningTypeID] varchar(36) NULL,
    [DosageFormName] varchar(200) NULL,
    [IngredientTotalQuantity] decimal(18,6) NULL,
    [IngredientTotalDescription] varchar(5000) NULL,
    [IngredientRemarks] varchar(8000) NULL,
    [PlaceboTotalQuantity] decimal(18,6) NULL,
    [PlaceboTotalDescription] varchar(5000) NULL,
    [PlaceboRemarks] varchar(8000) NULL,
    [UsePlacebo] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [TherapeuticActions] varchar(8000) NULL
);
CREATE TABLE dbo.[ProcessProductIngredient] (
    [ProcessProductIngredientID] varchar(36) NULL,
    [ProcessID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [IngredientTypeID] varchar(36) NULL,
    [IngredientID] varchar(36) NULL,
    [DeclaredIngredientName] varchar(1000) NULL,
    [Quantity] decimal(18,6) NULL,
    [UnitDescription] varchar(5000) NULL,
    [DisplayOrder] int NULL,
    [Remarks] varchar(5000) NULL,
    [IsPlacebo] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProcessProductPresentation] (
    [ProcessProductPresentationID] varchar(36) NULL,
    [ProcessID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [ProductPresentationID] varchar(36) NULL,
    [ProductPresentationCode] varchar(1000) NULL,
    [ProductPresentationClassName] varchar(200) NULL,
    [ProductPresentationName] varchar(1000) NULL,
    [PackagingDescription] nvarchar(436) NULL,
    [ContentDescription] varchar(200) NULL,
    [PresentationShelfLifeText] varchar(500) NULL,
    [UnitBarCode] varchar(200) NULL,
    [BoxBarCode] varchar(200) NULL,
    [Accessories] varchar(1000) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProcessStatus] (
    [ProcessStatusID] varchar(36) NULL,
    [ProcessStatusName] varchar(200) NULL,
    [ForegroundColor] varchar(36) NULL,
    [BackgroundColor] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProcessStepFile] (
    [ProcessStepFileID] varchar(36) NULL,
    [FileID] varchar(36) NULL,
    [DocumentTypeID] varchar(36) NULL,
    [ProcessID] varchar(36) NULL,
    [StepID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [ProductPresentationID] varchar(36) NULL,
    [DistributorID] varchar(36) NULL,
    [Remarks] varchar(max) NULL,
    [Active] bit NULL,
    [VersionNumber] smallint NULL,
    [RevisionNumber] smallint NULL,
    [StepStatusID] varchar(36) NULL,
    [DocumentClassID] varchar(36) NULL,
    [DocumentStatusID] varchar(36) NULL,
    [ExpirationDate] date NULL,
    [ProcessStepID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProcessType] (
    [ProcessTypeID] varchar(36) NULL,
    [ProcessTypeName] varchar(200) NULL,
    [ProcessClassID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[Product] (
    [ProductID] varchar(36) NULL,
    [ProductName] varchar(1000) NULL,
    [ProductDescription] varchar(max) NULL,
    [ProductCode] varchar(200) NULL,
    [CompanyID] varchar(36) NULL,
    [ProductBrandID] varchar(36) NULL,
    [CountryID] varchar(36) NULL,
    [ProductCategoryID] varchar(36) NULL,
    [ProductSubCategoryID] varchar(36) NULL,
    [ProductSubClassID] varchar(36) NULL,
    [ProductFamilyID] varchar(36) NULL,
    [ATCCode] varchar(200) NULL,
    [StoringConditionID] varchar(36) NULL,
    [StoringConditionText] varchar(500) NULL,
    [ShelfLife] int NULL,
    [ShelfLifeOpened] int NULL,
    [ShelfLifeText] varchar(500) NULL,
    [ManufacturerID] varchar(36) NULL,
    [TraderID] varchar(36) NULL,
    [DosageFormID] varchar(36) NULL,
    [AdministrationRouteID] varchar(36) NULL,
    [ProductStatusID] varchar(36) NULL,
    [OpenedConditionID] varchar(36) NULL,
    [ProductLineID] varchar(36) NULL,
    [Indications] varchar(max) NULL,
    [IngredientTotalQuantity] decimal(18,6) NULL,
    [IngredientTotalDescription] varchar(5000) NULL,
    [IngredientRemarks] varchar(max) NULL,
    [PlaceboTotalQuantity] decimal(18,6) NULL,
    [PlaceboTotalDescription] varchar(5000) NULL,
    [PlaceboRemarks] varchar(max) NULL,
    [Remarks] varchar(max) NULL,
    [UsePlacebo] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [TeamID] varchar(36) NULL,
    [RowVisibilityID] varchar(36) NULL,
    [TherapeuticActions] varchar(max) NULL,
    [ProductJSON] nvarchar(max) NULL,
    [DeletedOn] datetimeoffset NULL
);
CREATE TABLE dbo.[ProductBrand] (
    [ProductBrandID] varchar(36) NULL,
    [ProductBrandName] varchar(200) NULL,
    [CompanyID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL,
    [TeamID] varchar(36) NULL,
    [RowVisibilityID] varchar(36) NULL
);
CREATE TABLE dbo.[ProductCategory] (
    [ProductCategoryID] varchar(36) NULL,
    [ProductCategoryName] varchar(200) NULL,
    [ProductFormatID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductCategoryFile] (
    [ProductCategoryFileID] varchar(36) NULL,
    [ProductCategoryID] varchar(36) NULL,
    [FileID] varchar(36) NULL,
    [DocumentTypeID] varchar(36) NULL,
    [DocumentStatusID] varchar(36) NULL,
    [Remarks] varchar(max) NULL,
    [ExpirationDate] date NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductCompanyPartnership] (
    [ProductCompanyPartnershipID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [PartnershipID] varchar(36) NULL,
    [CompanyID] varchar(36) NULL,
    [CompanyPlantID] varchar(36) NULL,
    [Remarks] varchar(509) NULL,
    [Active] bit NULL,
    [DisplayOrder] int NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductFamily] (
    [ProductFamilyID] varchar(36) NULL,
    [ProductFamilyName] varchar(200) NULL,
    [CompanyID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductFile] (
    [ProductFileID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [FileID] varchar(36) NULL,
    [DocumentTypeID] varchar(36) NULL,
    [DocumentStatusID] varchar(36) NULL,
    [Remarks] varchar(max) NULL,
    [ExpirationDate] date NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductIngredient] (
    [ProductIngredientID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [IngredientTypeID] varchar(36) NULL,
    [IngredientID] varchar(36) NULL,
    [IngredientText] varchar(400) NULL,
    [Quantity] decimal(18,6) NULL,
    [UnitDescription] varchar(5000) NULL,
    [Remarks] varchar(5000) NULL,
    [DisplayOrder] int NULL,
    [IsPlacebo] bit NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductLine] (
    [ProductLineID] varchar(36) NULL,
    [ProductLineName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductPresentation] (
    [ProductPresentationID] varchar(36) NULL,
    [ProductID] varchar(36) NULL,
    [ProductPresentationCode] varchar(1000) NULL,
    [UnitOfMeasureID] varchar(36) NULL,
    [UnitContent] decimal(18,3) NULL,
    [ProductPresentationName] varchar(1000) NULL,
    [PresentationShelfLifeText] varchar(500) NULL,
    [ContentDescription] varchar(200) NULL,
    [UnitBarCode] varchar(200) NULL,
    [BoxBarCode] varchar(200) NULL,
    [UnitsPerContainer] int NULL,
    [Active] bit NULL,
    [PackagingID] varchar(36) NULL,
    [ProductPresentationClassID] varchar(36) NULL,
    [Accessories] varchar(1000) NULL,
    [Remarks] varchar(1000) NULL,
    [ProductPresentationJSON] nvarchar(max) NULL,
    [DisplayOrder] int NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductPresentationClass] (
    [ProductPresentationClassID] varchar(36) NULL,
    [ProductPresentationClassName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductPresentationFile] (
    [ProductPresentationFileID] varchar(36) NULL,
    [ProductPresentationID] varchar(36) NULL,
    [FileID] varchar(36) NULL,
    [DocumentTypeID] varchar(36) NULL,
    [DocumentStatusID] varchar(36) NULL,
    [Remarks] varchar(max) NULL,
    [ExpirationDate] date NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductStatus] (
    [ProductStatusID] varchar(36) NULL,
    [ProductStatusName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductSubCategory] (
    [ProductSubCategoryID] varchar(36) NULL,
    [ProductSubCategoryName] varchar(200) NULL,
    [ProductCategoryID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProductSubClass] (
    [ProductSubClassID] varchar(36) NULL,
    [ProductSubClassName] varchar(200) NULL,
    [ProductSubCategoryID] varchar(36) NULL,
    [ProductCategoryID] varchar(36) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[ProvisioningType] (
    [ProvisioningTypeID] varchar(36) NULL,
    [ProvisioningTypeName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[StoringCondition] (
    [StoringConditionID] varchar(36) NULL,
    [StoringConditionName] varchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[TrackingStatus] (
    [TrackingStatusID] varchar(36) NULL,
    [TrackingStatusName] varchar(200) NULL,
    [DisplayOrder] int NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
CREATE TABLE dbo.[UnitOfMeasure] (
    [UnitOfMeasureID] varchar(36) NULL,
    [UnitOfMeasureName] nvarchar(200) NULL,
    [CreatedOn] datetimeoffset NULL,
    [CreatedBy] varchar(200) NULL,
    [LastModifiedOn] datetimeoffset NULL,
    [LastModifiedBy] varchar(200) NULL
);
