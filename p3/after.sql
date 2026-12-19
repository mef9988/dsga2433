CREATE TABLE CompanyCode (
    CompanyCode CHAR(4) NOT NULL,
    CompanyName VARCHAR(100) NOT NULL,
    LegacyCompanyNo VARCHAR(25),
    CONSTRAINT PK_CompanyCode PRIMARY KEY (CompanyCode)
);

CREATE TABLE GeoCode (
    GeoCode VARCHAR(10) NOT NULL,
    GeoDescription VARCHAR(100),
    CONSTRAINT PK_GeoCode PRIMARY KEY (GeoCode)
);

CREATE TABLE Level (
    Level VARCHAR(10) NOT NULL,
    LevelName VARCHAR(100) NOT NULL,
    LevelAbbreviation VARCHAR(30),
    CONSTRAINT PK_Level PRIMARY KEY (Level)
);

CREATE TABLE State (
    StateCode CHAR(2) NOT NULL,
    StateName VARCHAR(100) NOT NULL,
    CONSTRAINT PK_State PRIMARY KEY (StateCode)
);

CREATE TABLE County (
    CountyCode CHAR(5) NOT NULL,
    StateCode CHAR(2) NOT NULL,
    CountyName VARCHAR(100) NOT NULL,
    CONSTRAINT PK_County PRIMARY KEY (CountyCode, StateCode),
    CONSTRAINT FK_County_State FOREIGN KEY (StateCode)
        REFERENCES State (StateCode)
);

CREATE TABLE CountyZipCode (
    ZipCode VARCHAR(10) NOT NULL,
    CountyCode CHAR(5) NOT NULL,
    StateCode CHAR(2) NOT NULL,
    CityName VARCHAR(50),
    CONSTRAINT PK_CountyZipCode PRIMARY KEY (ZipCode, CountyCode, StateCode),
    CONSTRAINT FK_CountyZipCode_County FOREIGN KEY (CountyCode, StateCode)
        REFERENCES County (CountyCode, StateCode)
);

CREATE TABLE Address (
    AddressID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    AddressLine1 VARCHAR(100) NOT NULL,
    AddressLine2 VARCHAR(100),
    ZipCode VARCHAR(10) NOT NULL,
    CountyCode CHAR(5) NOT NULL,
    StateCode CHAR(2) NOT NULL,
    CONSTRAINT PK_Address PRIMARY KEY (AddressID),
    CONSTRAINT FK_Address_CountyZip FOREIGN KEY (ZipCode, CountyCode, StateCode)
        REFERENCES CountyZipCode (ZipCode, CountyCode, StateCode)
);

CREATE TABLE GovernmentAgency (
    AgencyID VARCHAR(20) NOT NULL,
    AgencyName VARCHAR(100) NOT NULL,
    AddressID INTEGER,
    CONSTRAINT PK_GovernmentAgency PRIMARY KEY (AgencyID),
    CONSTRAINT FK_GovAgency_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE GovAgencyDefinition (
    AgencyID VARCHAR(20) NOT NULL,
    DefinitionCode VARCHAR(30) NOT NULL,
    DefinitionDescription VARCHAR(255),
    CONSTRAINT PK_GovAgencyDefinition PRIMARY KEY (AgencyID, DefinitionCode),
    CONSTRAINT FK_GovAgencyDef_Agency FOREIGN KEY (AgencyID)
        REFERENCES GovernmentAgency (AgencyID)
);

CREATE TABLE Product_h (
    LineOfBusiness VARCHAR(20) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_Product_h PRIMARY KEY (LineOfBusiness)
);

CREATE TABLE ProductSeries_h (
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_ProductSeries_h PRIMARY KEY (LineOfBusiness, SeriesName),
    CONSTRAINT FK_ProductSeries_Product FOREIGN KEY (LineOfBusiness)
        REFERENCES Product_h (LineOfBusiness)
);

CREATE TABLE RateTier (
    SeriesName VARCHAR(50) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    RateTierCode VARCHAR(20) NOT NULL,
    TierMultiplier NUMERIC(6, 3),
    CONSTRAINT PK_RateTier PRIMARY KEY (SeriesName, LineOfBusiness, RateTierCode),
    CONSTRAINT FK_RateTier_Series FOREIGN KEY (LineOfBusiness, SeriesName)
        REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE RenewalQualifierRate (
    SeriesName VARCHAR(50) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    QualifierCode VARCHAR(20) NOT NULL,
    RenewalRate NUMERIC(6, 3),
    CONSTRAINT PK_RenewalQualifierRate PRIMARY KEY (SeriesName, LineOfBusiness, QualifierCode),
    CONSTRAINT FK_RenewalQualRate_Series FOREIGN KEY (LineOfBusiness, SeriesName)
        REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE ProductSeriesGuideline (
    PSGName VARCHAR(50) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_ProductSeriesGuideline PRIMARY KEY (PSGName, LineOfBusiness, SeriesName),
    CONSTRAINT FK_PSG_Series FOREIGN KEY (LineOfBusiness, SeriesName)
        REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE ProductPlan_h (
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    RatebookLocationCode VARCHAR(30),
    PlanCode VARCHAR(30),
    Description VARCHAR(255),
    Benefit VARCHAR(30),
    AnnualizedPremium NUMERIC(12, 2),
    CONSTRAINT PK_ProductPlan_h PRIMARY KEY (LineOfBusiness, SeriesName, PlanName),
    CONSTRAINT FK_ProductPlan_Series FOREIGN KEY (LineOfBusiness, SeriesName)
        REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE ProductPlan_GovernmentAgency (
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    AgencyID VARCHAR(20) NOT NULL,
    FilingApprovalDate DATE,
    CONSTRAINT PK_ProductPlan_GovAgency PRIMARY KEY (LineOfBusiness, SeriesName, PlanName, AgencyID),
    CONSTRAINT FK_PPGA_Plan FOREIGN KEY (LineOfBusiness, SeriesName, PlanName)
        REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName),
    CONSTRAINT FK_PPGA_Agency FOREIGN KEY (AgencyID)
        REFERENCES GovernmentAgency (AgencyID)
);

CREATE TABLE ProductRider_h (
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    RateBookLocationCode VARCHAR(30),
    Description VARCHAR(255),
    AnnualizedPremium NUMERIC(12, 2),
    CONSTRAINT PK_ProductRider_h PRIMARY KEY (LineOfBusiness, SeriesName, PlanName, RiderName),
    CONSTRAINT FK_ProductRider_Plan FOREIGN KEY (LineOfBusiness, SeriesName, PlanName)
        REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE ProductPlanGuidelines (
    PPGName VARCHAR(50) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_ProductPlanGuidelines PRIMARY KEY (PPGName, LineOfBusiness, SeriesName, PlanName, RiderName),
    CONSTRAINT FK_PPG_Rider FOREIGN KEY (LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ProductRider_h (LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE DocumentArtifact (
    DocumentID VARCHAR(20) NOT NULL,
    DocumentClass VARCHAR(30) NOT NULL,
    DocumentType VARCHAR(30) NOT NULL,
    MimeType VARCHAR(50) NOT NULL,
    S3BucketName VARCHAR(100) NOT NULL,
    S3ObjectKey VARCHAR(255) NOT NULL,
    StorageURI VARCHAR(500) NOT NULL,
    FileSizeBytes BIGINT,
    FileHashSHA256 CHAR(64),
    DateReceived DATE NOT NULL,
    ProcessedDate DATE,
    ExtractedMetadata JSONB,
    SearchVector TSVECTOR,
    CONSTRAINT PK_DocumentArtifact PRIMARY KEY (DocumentID),
    CONSTRAINT UQ_DocumentArtifact_URI UNIQUE (StorageURI)
);

CREATE TABLE Customer (
    CustomerID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    CustLastName VARCHAR(50) NOT NULL,
    CustFirstName VARCHAR(50) NOT NULL,
    CustMiddleInitial CHAR(1),
    CustSuffix VARCHAR(10),
    CustDOB DATE NOT NULL,
    CustSalutation VARCHAR(10),
    CusteMailAddress VARCHAR(100),
    Gender CHAR(1),
    SSN_TIN VARCHAR(15),
    SSNType VARCHAR(10),
    CustomerLegacyID VARCHAR(20),
    WithholdingCode VARCHAR(30),
    PreferredLanguage VARCHAR(30),
    StartDate DATE,
    EndDate DATE,
    NonForfeitureOptionCode VARCHAR(20),
    TaxQualificationCode VARCHAR(20),
    CustomerExtendedAttributes JSONB,
    CONSTRAINT PK_Customer PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customer_SSN_TIN UNIQUE (SSN_TIN),
    CONSTRAINT UQ_Customer_NaturalKey UNIQUE (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE CustomerRelation (
    CustomerID INTEGER NOT NULL,
    RelatedCustomerID INTEGER NOT NULL,
    RelationToCustomer VARCHAR(25) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_CustomerRelation PRIMARY KEY (CustomerID, RelatedCustomerID, RelationToCustomer, StartDate),
    CONSTRAINT FK_CustRel_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_CustRel_RelatedCustomer FOREIGN KEY (RelatedCustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE CustomerAddress (
    CustomerID INTEGER NOT NULL,
    AddressID INTEGER NOT NULL,
    AnnualStartDate DATE NOT NULL,
    AnnualEndDate DATE,
    AddressTypeCode VARCHAR(20),
    SeasonalResidencyFlag BOOLEAN,
    CONSTRAINT PK_CustomerAddress PRIMARY KEY (CustomerID, AddressID, AnnualStartDate),
    CONSTRAINT FK_CustAddr_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_CustAddr_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE CustomerImage (
    DocumentID VARCHAR(20) NOT NULL,
    CustomerID INTEGER NOT NULL,
    VerificationStatus VARCHAR(20),
    CONSTRAINT PK_CustomerImage PRIMARY KEY (DocumentID, CustomerID),
    CONSTRAINT FK_CustImage_Document FOREIGN KEY (DocumentID)
        REFERENCES DocumentArtifact (DocumentID),
    CONSTRAINT FK_CustImage_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE CustomerAlias (
    CustomerAliasID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    CustomerID INTEGER NOT NULL,
    AliasLastName VARCHAR(50) NOT NULL,
    AliasFirstName VARCHAR(50) NOT NULL,
    AliasMiddleInitial CHAR(1),
    AliasSuffix VARCHAR(10),
    AliasDOB DATE,
    AliasSalutation VARCHAR(10),
    AliaseMailAddress VARCHAR(100),
    Gender CHAR(1),
    SSN_TIN VARCHAR(15),
    SSNType VARCHAR(10),
    CONSTRAINT PK_CustomerAlias PRIMARY KEY (CustomerAliasID),
    CONSTRAINT FK_CustomerAlias_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE Account_h (
    AccountID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    AccountName VARCHAR(100) NOT NULL,
    AccountName2 VARCHAR(100),
    AddressID INTEGER NOT NULL,
    CompanyCode CHAR(4) NOT NULL,
    TaxIDNumber VARCHAR(15),
    NumberOfEmployees INTEGER,
    NumberOfEmployeesDate DATE,
    ActivityStatus VARCHAR(30),
    ActivityStatusDate DATE,
    GroupNumber VARCHAR(25),
    LegacyFlexID VARCHAR(20),
    AccountEstablishedDate DATE,
    PlanYearStartDate DATE,
    PlanYearEndDate DATE,
    SubsequentYearStartDate DATE,
    IndustryDescription VARCHAR(255),
    DualCompanyFlag BOOLEAN,
    ComplexAccountFlag BOOLEAN,
    StandardIndustryCode VARCHAR(30),
    CONSTRAINT PK_Account_h PRIMARY KEY (AccountID),
    CONSTRAINT UQ_Account_NaturalKey UNIQUE (AccountName, AccountName2, AddressID, CompanyCode),
    CONSTRAINT FK_Account_CompanyCode FOREIGN KEY (CompanyCode)
        REFERENCES CompanyCode (CompanyCode),
    CONSTRAINT FK_Account_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE AdminRole (
    AdminRole VARCHAR(25) NOT NULL,
    AdminDescription VARCHAR(255),
    CONSTRAINT PK_AdminRole PRIMARY KEY (AdminRole)
);

CREATE TABLE Administrator (
    AdministratorID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    AdminLastName VARCHAR(50) NOT NULL,
    AdminFirstName VARCHAR(50) NOT NULL,
    AdminMiddleInitial CHAR(1),
    AdminSuffix VARCHAR(10),
    AddressID INTEGER NOT NULL,
    Phone VARCHAR(20),
    FaxNumber VARCHAR(20),
    EmailAddress VARCHAR(100),
    CONSTRAINT PK_Administrator PRIMARY KEY (AdministratorID),
    CONSTRAINT FK_Administrator_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE Acct_AcctAdmin (
    AccountID INTEGER NOT NULL,
    AdministratorID INTEGER NOT NULL,
    AdminRole VARCHAR(25) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_Acct_AcctAdmin PRIMARY KEY (AccountID, AdministratorID, AdminRole, StartDate),
    CONSTRAINT FK_AcctAdmin_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctAdmin_Administrator FOREIGN KEY (AdministratorID)
        REFERENCES Administrator (AdministratorID),
    CONSTRAINT FK_AcctAdmin_Role FOREIGN KEY (AdminRole)
        REFERENCES AdminRole (AdminRole)
);

CREATE TABLE AccountRelation (
    AccountID INTEGER NOT NULL,
    MasterAccountID INTEGER NOT NULL,
    RelationshipType VARCHAR(25) NOT NULL,
    RelationTypeDate DATE,
    CONSTRAINT PK_AccountRelation PRIMARY KEY (AccountID, MasterAccountID, RelationshipType),
    CONSTRAINT FK_AcctRel_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctRel_MasterAccount FOREIGN KEY (MasterAccountID)
        REFERENCES Account_h (AccountID)
);

CREATE TABLE AccountEligibility (
    AccountID INTEGER NOT NULL,
    EligibilityCode VARCHAR(30) NOT NULL,
    EffectiveDate DATE,
    CONSTRAINT PK_AccountEligibility PRIMARY KEY (AccountID, EligibilityCode),
    CONSTRAINT FK_AcctElig_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID)
);

CREATE TABLE Account_Member (
    AccountID INTEGER NOT NULL,
    CustomerID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    FSAContributionAmount NUMERIC(12, 2),
    CustBAcctDepartment VARCHAR(30),
    EndDate DATE,
    CONSTRAINT PK_Account_Member PRIMARY KEY (AccountID, CustomerID, StartDate),
    CONSTRAINT FK_AcctMember_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctMember_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE AccountLegacyAlias (
    AccountID INTEGER NOT NULL,
    AliasSource VARCHAR(30) NOT NULL,
    AliasID VARCHAR(20) NOT NULL,
    AliasName VARCHAR(100),
    AliasAddressID INTEGER,
    CONSTRAINT PK_AccountLegacyAlias PRIMARY KEY (AccountID, AliasSource, AliasID),
    CONSTRAINT FK_AcctLegacyAlias_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctLegacyAlias_Address FOREIGN KEY (AliasAddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE BillingAccount_h (
    BillingAccountID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    BAcctName VARCHAR(100) NOT NULL,
    BAcctName2 VARCHAR(100),
    BillingAddressID INTEGER NOT NULL,
    GroupNumber VARCHAR(25),
    TaxIDNumber VARCHAR(15),
    GeoCode VARCHAR(10),
    OnlineBillingFlag BOOLEAN,
    CONSTRAINT PK_BillingAccount_h PRIMARY KEY (BillingAccountID),
    CONSTRAINT UQ_BillingAccount_NaturalKey UNIQUE (BAcctName, BAcctName2, BillingAddressID),
    CONSTRAINT FK_BillingAccount_Address FOREIGN KEY (BillingAddressID)
        REFERENCES Address (AddressID),
    CONSTRAINT FK_BillingAccount_GeoCode FOREIGN KEY (GeoCode)
        REFERENCES GeoCode (GeoCode)
);

CREATE TABLE Account_BillingAccount (
    AccountID INTEGER NOT NULL,
    BillingAccountID INTEGER NOT NULL,
    RelationshipType VARCHAR(25) NOT NULL,
    StartDate DATE NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    AccountType VARCHAR(30) NOT NULL,
    BillingFrequency VARCHAR(30),
    NonBillableMonths INTEGER,
    EnrollmentPeriodLength INTEGER,
    FSAClaimsReimbursementMethod VARCHAR(30),
    FSAPlanType VARCHAR(30),
    FSA_URMCap NUMERIC(12, 2),
    SpecificationCode VARCHAR(30),
    RCodeAccountFlag BOOLEAN,
    RCodeAssocFlag BOOLEAN,
    RCodeCustomerFlag BOOLEAN,
    CONSTRAINT PK_Account_BillingAccount PRIMARY KEY (
        AccountID, BillingAccountID, RelationshipType, StartDate, LineOfBusiness, AccountType
    ),
    CONSTRAINT FK_AcctBAcct_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctBAcct_BillingAccount FOREIGN KEY (BillingAccountID)
        REFERENCES BillingAccount_h (BillingAccountID),
    CONSTRAINT FK_AcctBAcct_LOB FOREIGN KEY (LineOfBusiness)
        REFERENCES Product_h (LineOfBusiness)
);

CREATE TABLE Account_Product (
    AccountID INTEGER NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_Account_Product PRIMARY KEY (AccountID, LineOfBusiness, SeriesName, PlanName),
    CONSTRAINT FK_AcctProd_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctProd_ProductPlan FOREIGN KEY (LineOfBusiness, SeriesName, PlanName)
        REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE BAcct_BAcctAdmin (
    BillingAccountID INTEGER NOT NULL,
    AdministratorID INTEGER NOT NULL,
    AdminRole VARCHAR(25) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_BAcct_BAcctAdmin PRIMARY KEY (BillingAccountID, AdministratorID, AdminRole, StartDate),
    CONSTRAINT FK_BAcctAdmin_BillingAccount FOREIGN KEY (BillingAccountID)
        REFERENCES BillingAccount_h (BillingAccountID),
    CONSTRAINT FK_BAcctAdmin_Administrator FOREIGN KEY (AdministratorID)
        REFERENCES Administrator (AdministratorID),
    CONSTRAINT FK_BAcctAdmin_Role FOREIGN KEY (AdminRole)
        REFERENCES AdminRole (AdminRole)
);

CREATE TABLE BillingAccountEligibility (
    BillingAccountID INTEGER NOT NULL,
    EligibilityCode VARCHAR(30) NOT NULL,
    EffectiveDate DATE,
    CONSTRAINT PK_BillingAccountEligibility PRIMARY KEY (BillingAccountID, EligibilityCode),
    CONSTRAINT FK_BAcctElig_BillingAccount FOREIGN KEY (BillingAccountID)
        REFERENCES BillingAccount_h (BillingAccountID)
);

CREATE TABLE Associate_h (
    AssociateID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    AssocLastName VARCHAR(50) NOT NULL,
    AssocFirstName VARCHAR(50) NOT NULL,
    AssocMiddleInitial CHAR(1),
    AssocSuffix VARCHAR(10),
    AssocDOB DATE NOT NULL,
    TenureDate DATE,
    CONSTRAINT PK_Associate_h PRIMARY KEY (AssociateID),
    CONSTRAINT UQ_Associate_NaturalKey UNIQUE (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE Associate_Customer (
    AssociateID INTEGER NOT NULL,
    CustomerID INTEGER NOT NULL,
    BeneficiaryRole VARCHAR(25) NOT NULL,
    StartDate DATE NOT NULL,
    CommissionSplitPct NUMERIC(6, 3),
    EndDate DATE,
    CONSTRAINT PK_Associate_Customer PRIMARY KEY (AssociateID, CustomerID, BeneficiaryRole, StartDate),
    CONSTRAINT FK_AssocCust_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID),
    CONSTRAINT FK_AssocCust_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE AssociateRole (
    Role VARCHAR(25) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_AssociateRole PRIMARY KEY (Role)
);

CREATE TABLE Employee (
    EmployeeID VARCHAR(20) NOT NULL,
    EmpLastName VARCHAR(50) NOT NULL,
    EmpFirstName VARCHAR(50) NOT NULL,
    EmpMiddleInitial CHAR(1),
    AddressID INTEGER,
    CONSTRAINT PK_Employee PRIMARY KEY (EmployeeID),
    CONSTRAINT FK_Employee_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE PhoneType (
    PhoneType VARCHAR(20) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_PhoneType PRIMARY KEY (PhoneType)
);

CREATE TABLE AssocPhone (
    AssociateID INTEGER NOT NULL,
    PhoneType VARCHAR(20) NOT NULL,
    PhoneNumber VARCHAR(20) NOT NULL,
    CONSTRAINT PK_AssocPhone PRIMARY KEY (AssociateID, PhoneType),
    CONSTRAINT FK_AssocPhone_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID),
    CONSTRAINT FK_AssocPhone_PhoneType FOREIGN KEY (PhoneType)
        REFERENCES PhoneType (PhoneType)
);

CREATE TABLE Territory (
    TerritoryID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    TerritoryName VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_Territory PRIMARY KEY (TerritoryID),
    CONSTRAINT UQ_Territory_NameStart UNIQUE (TerritoryName, StartDate)
);

CREATE TABLE TerritoryCoordinator (
    TerritoryID INTEGER NOT NULL,
    EmployeeID VARCHAR(20) NOT NULL,
    StartDate DATE NOT NULL,
    Level VARCHAR(10),
    EndDate DATE,
    CONSTRAINT PK_TerritoryCoordinator PRIMARY KEY (TerritoryID, EmployeeID, StartDate),
    CONSTRAINT FK_TerrCoord_Territory FOREIGN KEY (TerritoryID)
        REFERENCES Territory (TerritoryID),
    CONSTRAINT FK_TerrCoord_Employee FOREIGN KEY (EmployeeID)
        REFERENCES Employee (EmployeeID),
    CONSTRAINT FK_TerrCoord_Level FOREIGN KEY (Level)
        REFERENCES Level (Level)
);

CREATE TABLE StateOperation (
    StateOperationID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    StateOperationName VARCHAR(100) NOT NULL,
    TerritoryID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_StateOperation PRIMARY KEY (StateOperationID),
    CONSTRAINT UQ_StateOperation_Natural UNIQUE (StateOperationName, TerritoryID, StartDate),
    CONSTRAINT FK_StateOp_Territory FOREIGN KEY (TerritoryID)
        REFERENCES Territory (TerritoryID)
);

CREATE TABLE StateOperationDivision (
    StateOpDivisionID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    StateOperationDivisionName VARCHAR(100) NOT NULL,
    StateOperationID INTEGER NOT NULL,
    StateCode CHAR(2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_StateOperationDivision PRIMARY KEY (StateOpDivisionID),
    CONSTRAINT UQ_StateOpDiv_Natural UNIQUE (StateOperationDivisionName, StateOperationID, StateCode, StartDate),
    CONSTRAINT FK_StateOpDiv_StateOp FOREIGN KEY (StateOperationID)
        REFERENCES StateOperation (StateOperationID),
    CONSTRAINT FK_StateOpDiv_State FOREIGN KEY (StateCode)
        REFERENCES State (StateCode)
);

CREATE TABLE StateRole (
    Role VARCHAR(25) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_StateRole PRIMARY KEY (Role)
);

CREATE TABLE StateCoordinators (
    StateCoordinatorID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    StateOpDivisionID INTEGER NOT NULL,
    Role VARCHAR(25) NOT NULL,
    Level VARCHAR(10) NOT NULL,
    AssociateID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_StateCoordinators PRIMARY KEY (StateCoordinatorID),
    CONSTRAINT UQ_StateCoordinators_Natural UNIQUE (StateOpDivisionID, Role, Level, AssociateID, StartDate),
    CONSTRAINT FK_StateCoord_Division FOREIGN KEY (StateOpDivisionID)
        REFERENCES StateOperationDivision (StateOpDivisionID),
    CONSTRAINT FK_StateCoord_Role FOREIGN KEY (Role)
        REFERENCES StateRole (Role),
    CONSTRAINT FK_StateCoord_Level FOREIGN KEY (Level)
        REFERENCES Level (Level),
    CONSTRAINT FK_StateCoord_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE StateAssistant (
    StateCoordinatorID INTEGER NOT NULL,
    AdminName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(20),
    EmailAddress VARCHAR(100),
    CONSTRAINT PK_StateAssistant PRIMARY KEY (StateCoordinatorID, AdminName),
    CONSTRAINT FK_StateAssistant_Coordinator FOREIGN KEY (StateCoordinatorID)
        REFERENCES StateCoordinators (StateCoordinatorID)
);

CREATE TABLE Region (
    RegionID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    RegionName VARCHAR(100) NOT NULL,
    StateOpDivisionID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_Region PRIMARY KEY (RegionID),
    CONSTRAINT UQ_Region_Natural UNIQUE (RegionName, StateOpDivisionID, StartDate),
    CONSTRAINT FK_Region_StateOpDiv FOREIGN KEY (StateOpDivisionID)
        REFERENCES StateOperationDivision (StateOpDivisionID)
);

CREATE TABLE Region_ZipCode (
    RegionID INTEGER NOT NULL,
    ZipCode VARCHAR(10) NOT NULL,
    CountyCode CHAR(5) NOT NULL,
    StateCode CHAR(2) NOT NULL,
    CONSTRAINT PK_Region_ZipCode PRIMARY KEY (RegionID, ZipCode, CountyCode, StateCode),
    CONSTRAINT FK_RegionZip_Region FOREIGN KEY (RegionID)
        REFERENCES Region (RegionID),
    CONSTRAINT FK_RegionZip_CountyZip FOREIGN KEY (ZipCode, CountyCode, StateCode)
        REFERENCES CountyZipCode (ZipCode, CountyCode, StateCode)
);

CREATE TABLE RegionRole (
    Role VARCHAR(25) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_RegionRole PRIMARY KEY (Role)
);

CREATE TABLE RegionalCoordinators (
    RegionalCoordinatorID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    RegionID INTEGER NOT NULL,
    Role VARCHAR(25) NOT NULL,
    Level VARCHAR(10) NOT NULL,
    AssociateID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_RegionalCoordinators PRIMARY KEY (RegionalCoordinatorID),
    CONSTRAINT UQ_RegionalCoord_Natural UNIQUE (RegionID, Role, Level, AssociateID, StartDate),
    CONSTRAINT FK_RegCoord_Region FOREIGN KEY (RegionID)
        REFERENCES Region (RegionID),
    CONSTRAINT FK_RegCoord_Role FOREIGN KEY (Role)
        REFERENCES RegionRole (Role),
    CONSTRAINT FK_RegCoord_Level FOREIGN KEY (Level)
        REFERENCES Level (Level),
    CONSTRAINT FK_RegCoord_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE RegionAssistant (
    RegionalCoordinatorID INTEGER NOT NULL,
    AdminName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(20),
    EmailAddress VARCHAR(100),
    CONSTRAINT PK_RegionAssistant PRIMARY KEY (RegionalCoordinatorID, AdminName),
    CONSTRAINT FK_RegionAssistant_Coordinator FOREIGN KEY (RegionalCoordinatorID)
        REFERENCES RegionalCoordinators (RegionalCoordinatorID)
);

CREATE TABLE District (
    DistrictID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    DistrictName VARCHAR(100) NOT NULL,
    RegionID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_District PRIMARY KEY (DistrictID),
    CONSTRAINT UQ_District_Natural UNIQUE (DistrictName, RegionID, StartDate),
    CONSTRAINT FK_District_Region FOREIGN KEY (RegionID)
        REFERENCES Region (RegionID)
);

CREATE TABLE DistrictRole (
    Role VARCHAR(25) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_DistrictRole PRIMARY KEY (Role)
);

CREATE TABLE DistrictCoordinators (
    DistrictCoordinatorID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    DistrictID INTEGER NOT NULL,
    Role VARCHAR(25) NOT NULL,
    Level VARCHAR(10) NOT NULL,
    AssociateID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_DistrictCoordinators PRIMARY KEY (DistrictCoordinatorID),
    CONSTRAINT UQ_DistrictCoord_Natural UNIQUE (DistrictID, Role, Level, AssociateID, StartDate),
    CONSTRAINT FK_DistCoord_District FOREIGN KEY (DistrictID)
        REFERENCES District (DistrictID),
    CONSTRAINT FK_DistCoord_Role FOREIGN KEY (Role)
        REFERENCES DistrictRole (Role),
    CONSTRAINT FK_DistCoord_Level FOREIGN KEY (Level)
        REFERENCES Level (Level),
    CONSTRAINT FK_DistCoord_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE DistrictAssistant (
    DistrictCoordinatorID INTEGER NOT NULL,
    AdminName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(20),
    EmailAddress VARCHAR(100),
    CONSTRAINT PK_DistrictAssistant PRIMARY KEY (DistrictCoordinatorID, AdminName),
    CONSTRAINT FK_DistrictAssistant_Coordinator FOREIGN KEY (DistrictCoordinatorID)
        REFERENCES DistrictCoordinators (DistrictCoordinatorID)
);

CREATE TABLE ASC_Coordinator (
    DistrictID INTEGER NOT NULL,
    Level VARCHAR(10) NOT NULL,
    AssociateID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_ASC_Coordinator PRIMARY KEY (DistrictID, Level, AssociateID, StartDate),
    CONSTRAINT FK_ASCCoord_District FOREIGN KEY (DistrictID)
        REFERENCES District (DistrictID),
    CONSTRAINT FK_ASCCoord_Level FOREIGN KEY (Level)
        REFERENCES Level (Level),
    CONSTRAINT FK_ASCCoord_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE CoordPositionProdChain (
    ProdChainID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    DistrictID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_CoordPositionProdChain PRIMARY KEY (ProdChainID),
    CONSTRAINT UQ_CoordPosProdChain_DistrictStart UNIQUE (DistrictID, StartDate),
    CONSTRAINT FK_CoordPosProdChain_District FOREIGN KEY (DistrictID)
        REFERENCES District (DistrictID)
);

CREATE TABLE Contest (
    ContestID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    ContestName VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    Prize VARCHAR(30),
    PrizeAmount NUMERIC(12, 2),
    EndDate DATE,
    CONSTRAINT PK_Contest PRIMARY KEY (ContestID),
    CONSTRAINT UQ_Contest_NameStart UNIQUE (ContestName, StartDate)
);

CREATE TABLE ContestCriteria (
    ContestID INTEGER NOT NULL,
    Criteria VARCHAR(30) NOT NULL,
    Threshold NUMERIC(12, 2),
    CONSTRAINT PK_ContestCriteria PRIMARY KEY (ContestID, Criteria),
    CONSTRAINT FK_ContestCriteria_Contest FOREIGN KEY (ContestID)
        REFERENCES Contest (ContestID)
);

CREATE TABLE Territory_Contest (
    TerritoryID INTEGER NOT NULL,
    ContestID INTEGER NOT NULL,
    CONSTRAINT PK_Territory_Contest PRIMARY KEY (TerritoryID, ContestID),
    CONSTRAINT FK_TerrContest_Territory FOREIGN KEY (TerritoryID)
        REFERENCES Territory (TerritoryID),
    CONSTRAINT FK_TerrContest_Contest FOREIGN KEY (ContestID)
        REFERENCES Contest (ContestID)
);

CREATE TABLE StateOpDiv_Contest (
    StateOpDivisionID INTEGER NOT NULL,
    ContestID INTEGER NOT NULL,
    CONSTRAINT PK_StateOpDiv_Contest PRIMARY KEY (StateOpDivisionID, ContestID),
    CONSTRAINT FK_StateOpDivContest_Div FOREIGN KEY (StateOpDivisionID)
        REFERENCES StateOperationDivision (StateOpDivisionID),
    CONSTRAINT FK_StateOpDivContest_Contest FOREIGN KEY (ContestID)
        REFERENCES Contest (ContestID)
);

CREATE TABLE Regional_Contest (
    RegionID INTEGER NOT NULL,
    ContestID INTEGER NOT NULL,
    CONSTRAINT PK_Regional_Contest PRIMARY KEY (RegionID, ContestID),
    CONSTRAINT FK_RegContest_Region FOREIGN KEY (RegionID)
        REFERENCES Region (RegionID),
    CONSTRAINT FK_RegContest_Contest FOREIGN KEY (ContestID)
        REFERENCES Contest (ContestID)
);

CREATE TABLE District_Contest (
    DistrictID INTEGER NOT NULL,
    ContestID INTEGER NOT NULL,
    CONSTRAINT PK_District_Contest PRIMARY KEY (DistrictID, ContestID),
    CONSTRAINT FK_DistContest_District FOREIGN KEY (DistrictID)
        REFERENCES District (DistrictID),
    CONSTRAINT FK_DistContest_Contest FOREIGN KEY (ContestID)
        REFERENCES Contest (ContestID)
);

CREATE TABLE Assoc_Contest (
    AssociateID INTEGER NOT NULL,
    ContestID INTEGER NOT NULL,
    QualificationStatus VARCHAR(20),
    CONSTRAINT PK_Assoc_Contest PRIMARY KEY (AssociateID, ContestID),
    CONSTRAINT FK_AssocContest_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID),
    CONSTRAINT FK_AssocContest_Contest FOREIGN KEY (ContestID)
        REFERENCES Contest (ContestID)
);

CREATE TABLE Assoc_DBAs (
    AssocDBAID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    DBAName VARCHAR(100) NOT NULL,
    AssociateID INTEGER NOT NULL,
    DBA_TIN VARCHAR(15),
    AssocPhone VARCHAR(20),
    ConsolAssocID VARCHAR(20),
    CorpEMailAddress VARCHAR(100),
    AddressID INTEGER,
    Description VARCHAR(255),
    StartDate DATE,
    CONSTRAINT PK_Assoc_DBAs PRIMARY KEY (AssocDBAID),
    CONSTRAINT UQ_Assoc_DBAs_Natural UNIQUE (DBAName, AssociateID),
    CONSTRAINT FK_AssocDBAs_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID),
    CONSTRAINT FK_AssocDBAs_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE WritingNumber (
    CompanyCode CHAR(4) NOT NULL,
    WritingNumber VARCHAR(25) NOT NULL,
    AssocDBAID INTEGER NOT NULL,
    IssueDate DATE,
    Status VARCHAR(30),
    VestedFlag BOOLEAN,
    TerminationDate DATE,
    ReinstatementDate DATE,
    NoPayRateNumerator INTEGER,
    NoPayRateDenominator INTEGER,
    CONSTRAINT PK_WritingNumber PRIMARY KEY (CompanyCode, WritingNumber),
    CONSTRAINT FK_WritingNumber_Company FOREIGN KEY (CompanyCode)
        REFERENCES CompanyCode (CompanyCode),
    CONSTRAINT FK_WritingNumber_AssocDBA FOREIGN KEY (AssocDBAID)
        REFERENCES Assoc_DBAs (AssocDBAID)
);

CREATE TABLE ManagerContract (
    ManagerContractID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    SitCode VARCHAR(15) NOT NULL,
    CompanyCode CHAR(4) NOT NULL,
    WritingNumber VARCHAR(25) NOT NULL,
    Level VARCHAR(10) NOT NULL,
    IssueDate DATE NOT NULL,
    ContractType VARCHAR(30),
    ContractSignDate DATE,
    ContractProcessDate DATE,
    ParentManagerContractID INTEGER,
    CommissionCode VARCHAR(30),
    Role VARCHAR(25),
    ProdChainID INTEGER,
    EndDate DATE,
    CONSTRAINT PK_ManagerContract PRIMARY KEY (ManagerContractID),
    CONSTRAINT UQ_ManagerContract_Natural UNIQUE (SitCode, CompanyCode, WritingNumber, Level, IssueDate),
    CONSTRAINT FK_MgrContract_WritingNumber FOREIGN KEY (CompanyCode, WritingNumber)
        REFERENCES WritingNumber (CompanyCode, WritingNumber),
    CONSTRAINT FK_MgrContract_Level FOREIGN KEY (Level)
        REFERENCES Level (Level),
    CONSTRAINT FK_MgrContract_Parent FOREIGN KEY (ParentManagerContractID)
        REFERENCES ManagerContract (ManagerContractID),
    CONSTRAINT FK_MgrContract_Role FOREIGN KEY (Role)
        REFERENCES AssociateRole (Role),
    CONSTRAINT FK_MgrContract_ProdChain FOREIGN KEY (ProdChainID)
        REFERENCES CoordPositionProdChain (ProdChainID)
);

CREATE TABLE Account_Associate (
    AccountAssociateID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    ManagerContractID INTEGER NOT NULL,
    AccountID INTEGER NOT NULL,
    StartDate DATE NOT NULL,
    Role VARCHAR(25) NOT NULL,
    StopDate DATE,
    CONSTRAINT PK_Account_Associate PRIMARY KEY (AccountAssociateID),
    CONSTRAINT UQ_Account_Associate_Natural UNIQUE (ManagerContractID, AccountID, StartDate, Role),
    CONSTRAINT FK_AcctAssoc_MgrContract FOREIGN KEY (ManagerContractID)
        REFERENCES ManagerContract (ManagerContractID),
    CONSTRAINT FK_AcctAssoc_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_AcctAssoc_Role FOREIGN KEY (Role)
        REFERENCES AssociateRole (Role)
);

CREATE TABLE AssociateService (
    AccountAssociateID INTEGER NOT NULL,
    LastServiceDate DATE NOT NULL,
    ServiceType VARCHAR(30),
    ServiceNotes TEXT,
    CONSTRAINT PK_AssociateService PRIMARY KEY (AccountAssociateID, LastServiceDate),
    CONSTRAINT FK_AssocService_AcctAssoc FOREIGN KEY (AccountAssociateID)
        REFERENCES Account_Associate (AccountAssociateID)
);

CREATE TABLE PayAdvance (
    AssociateID INTEGER NOT NULL,
    AdvanceDate DATE NOT NULL,
    AdvanceAmount NUMERIC(12, 2) NOT NULL,
    CONSTRAINT PK_PayAdvance PRIMARY KEY (AssociateID, AdvanceDate),
    CONSTRAINT FK_PayAdvance_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE AssocRelation (
    AssociateID INTEGER NOT NULL,
    RelatedAssociateID INTEGER NOT NULL,
    RelationType VARCHAR(25) NOT NULL,
    RelationTypeDate DATE NOT NULL,
    RelationTypeStopDate DATE,
    CONSTRAINT PK_AssocRelation PRIMARY KEY (AssociateID, RelatedAssociateID, RelationType, RelationTypeDate),
    CONSTRAINT FK_AssocRel_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID),
    CONSTRAINT FK_AssocRel_RelatedAssociate FOREIGN KEY (RelatedAssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE Material (
    MaterialName VARCHAR(100) NOT NULL,
    MaterialDescription VARCHAR(255),
    CONSTRAINT PK_Material PRIMARY KEY (MaterialName)
);

CREATE TABLE AssocMaterial (
    AssociateID INTEGER NOT NULL,
    MaterialName VARCHAR(100) NOT NULL,
    AssignedDate DATE,
    CONSTRAINT PK_AssocMaterial PRIMARY KEY (AssociateID, MaterialName),
    CONSTRAINT FK_AssocMat_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID),
    CONSTRAINT FK_AssocMat_Material FOREIGN KEY (MaterialName)
        REFERENCES Material (MaterialName)
);

CREATE TABLE License (
    LicenseState CHAR(2) NOT NULL,
    LicenseNumber VARCHAR(25) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    IssueDate DATE,
    ExpirationDate DATE,
    CONSTRAINT PK_License PRIMARY KEY (LicenseState, LicenseNumber, LineOfBusiness),
    CONSTRAINT FK_License_State FOREIGN KEY (LicenseState)
        REFERENCES State (StateCode),
    CONSTRAINT FK_License_LOB FOREIGN KEY (LineOfBusiness)
        REFERENCES Product_h (LineOfBusiness)
);

CREATE TABLE License_WritingNumber (
    LicenseState CHAR(2) NOT NULL,
    LicenseNumber VARCHAR(25) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    CompanyCode CHAR(4) NOT NULL,
    WritingNumber VARCHAR(25) NOT NULL,
    CONSTRAINT PK_License_WritingNumber PRIMARY KEY (
        LicenseState, LicenseNumber, LineOfBusiness, CompanyCode, WritingNumber
    ),
    CONSTRAINT FK_LicWN_License FOREIGN KEY (LicenseState, LicenseNumber, LineOfBusiness)
        REFERENCES License (LicenseState, LicenseNumber, LineOfBusiness),
    CONSTRAINT FK_LicWN_WritingNumber FOREIGN KEY (CompanyCode, WritingNumber)
        REFERENCES WritingNumber (CompanyCode, WritingNumber)
);

CREATE TABLE Prospect (
    ProspectID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    ProspectName VARCHAR(100) NOT NULL,
    AddressID INTEGER NOT NULL,
    AccountID INTEGER,
    ProspectPhone VARCHAR(20),
    ContactDate DATE,
    AssociateID INTEGER,
    CONSTRAINT PK_Prospect PRIMARY KEY (ProspectID),
    CONSTRAINT UQ_Prospect_NameAddress UNIQUE (ProspectName, AddressID),
    CONSTRAINT FK_Prospect_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID),
    CONSTRAINT FK_Prospect_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_Prospect_Associate FOREIGN KEY (AssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE ProspectItem (
    ProspectItemID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    ProspectID INTEGER NOT NULL,
    ItemDescription VARCHAR(255) NOT NULL,
    CONSTRAINT PK_ProspectItem PRIMARY KEY (ProspectItemID),
    CONSTRAINT FK_ProspectItem_Prospect FOREIGN KEY (ProspectID)
        REFERENCES Prospect (ProspectID)
);

CREATE TABLE FinancialInstitution (
    FinancialInstitutionID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    FIName VARCHAR(100) NOT NULL,
    AddressID INTEGER NOT NULL,
    FIPhone VARCHAR(20) NOT NULL,
    RoutingTransitNumber VARCHAR(15),
    CONSTRAINT PK_FinancialInstitution PRIMARY KEY (FinancialInstitutionID),
    CONSTRAINT UQ_FinancialInstitution_Natural UNIQUE (FIName, AddressID, FIPhone),
    CONSTRAINT FK_FinInst_Address FOREIGN KEY (AddressID)
        REFERENCES Address (AddressID)
);

CREATE TABLE PaymentInstrument (
    PaymentInstrumentID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    CustomerID INTEGER,
    FinancialInstitutionID INTEGER,
    PaymentMethodType VARCHAR(20) NOT NULL,
    CardType VARCHAR(30),
    CreditCardNoMasked VARCHAR(30),
    CardExpirationDate DATE,
    BankingTransitNumber VARCHAR(30),
    BankingAccountType VARCHAR(30),
    BankingAccountNumberMasked VARCHAR(30),
    ActiveFlag BOOLEAN DEFAULT TRUE,
    CONSTRAINT PK_PaymentInstrument PRIMARY KEY (PaymentInstrumentID),
    CONSTRAINT FK_PaymentInst_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_PaymentInst_FinInst FOREIGN KEY (FinancialInstitutionID)
        REFERENCES FinancialInstitution (FinancialInstitutionID)
);

CREATE TABLE Contract_h (
    ContractNumber VARCHAR(25) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    AccountID INTEGER,
    IndividualCompanyCode CHAR(4),
    DefaultPaymentInstrumentID INTEGER,
    ActivityStatus VARCHAR(30),
    ActivityStatusDate DATE,
    CoverageType VARCHAR(30),
    BillingMethod VARCHAR(30),
    SuspendCode VARCHAR(30),
    ExceptionCode VARCHAR(30),
    EffectiveDate DATE,
    AutoPremiumLoan BOOLEAN,
    PremiumPaymentLimit NUMERIC(12, 2),
    SubstandardRate NUMERIC(6, 3),
    ValuationInterestCode VARCHAR(30),
    SupplementalBenefitPlan VARCHAR(30),
    SpecialAssemblyCode VARCHAR(30),
    WholeLifeFlag BOOLEAN,
    PayUpDate DATE,
    Duration INTEGER,
    Language VARCHAR(30),
    GrandfatheredPolicyFlag BOOLEAN,
    GuaranteedIssueCode VARCHAR(20),
    StatutoryStateCode CHAR(2),
    PolicyMasterExtendedJSON JSONB,
    CONSTRAINT PK_Contract_h PRIMARY KEY (ContractNumber),
    CONSTRAINT FK_Contract_ProductPlan FOREIGN KEY (LineOfBusiness, SeriesName, PlanName)
        REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName),
    CONSTRAINT FK_Contract_Account FOREIGN KEY (AccountID)
        REFERENCES Account_h (AccountID),
    CONSTRAINT FK_Contract_IndCompany FOREIGN KEY (IndividualCompanyCode)
        REFERENCES CompanyCode (CompanyCode),
    CONSTRAINT FK_Contract_PaymentInst FOREIGN KEY (DefaultPaymentInstrumentID)
        REFERENCES PaymentInstrument (PaymentInstrumentID)
);

CREATE TABLE LegacyPolicy_Account (
    AccountID INTEGER NOT NULL,
    AliasSource VARCHAR(30) NOT NULL,
    AliasID VARCHAR(20) NOT NULL,
    ContractNumber VARCHAR(25) NOT NULL,
    CONSTRAINT PK_LegacyPolicy_Account PRIMARY KEY (AccountID, AliasSource, AliasID, ContractNumber),
    CONSTRAINT FK_LegPolAcct_Alias FOREIGN KEY (AccountID, AliasSource, AliasID)
        REFERENCES AccountLegacyAlias (AccountID, AliasSource, AliasID),
    CONSTRAINT FK_LegPolAcct_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE Contract_PayAdvance (
    ContractNumber VARCHAR(25) NOT NULL,
    AdvanceSequenceNo INTEGER NOT NULL,
    AdvanceCategoryCode VARCHAR(20),
    MaxAdvanceLimitAmount NUMERIC(12, 2),
    AdvanceRecoveryRate NUMERIC(6, 3),
    CONSTRAINT PK_Contract_PayAdvance PRIMARY KEY (ContractNumber, AdvanceSequenceNo),
    CONSTRAINT FK_ContractPayAdv_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE ContractUnderwriting (
    Underwriter VARCHAR(30) NOT NULL,
    ContractNumber VARCHAR(25) NOT NULL,
    DecisionCode VARCHAR(20),
    DecisionDate DATE,
    CONSTRAINT PK_ContractUnderwriting PRIMARY KEY (Underwriter, ContractNumber),
    CONSTRAINT FK_ContractUW_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE UnderWritingImage (
    Underwriter VARCHAR(30) NOT NULL,
    ContractNumber VARCHAR(25) NOT NULL,
    DocumentID VARCHAR(20) NOT NULL,
    ReviewStatus VARCHAR(20),
    CONSTRAINT PK_UnderWritingImage PRIMARY KEY (Underwriter, ContractNumber, DocumentID),
    CONSTRAINT FK_UWImage_ContractUW FOREIGN KEY (Underwriter, ContractNumber)
        REFERENCES ContractUnderwriting (Underwriter, ContractNumber),
    CONSTRAINT FK_UWImage_Document FOREIGN KEY (DocumentID)
        REFERENCES DocumentArtifact (DocumentID)
);

CREATE TABLE FLEXAgreement (
    ContractNumber VARCHAR(25) NOT NULL,
    TransitCivFlag BOOLEAN,
    CONSTRAINT PK_FLEXAgreement PRIMARY KEY (ContractNumber),
    CONSTRAINT FK_FLEXAgreement_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE AHPolicy (
    ContractNumber VARCHAR(25) NOT NULL,
    EliminationPeriodDays INTEGER,
    BenefitPeriodMonths INTEGER,
    CONSTRAINT PK_AHPolicy PRIMARY KEY (ContractNumber),
    CONSTRAINT FK_AHPolicy_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE AHPolicyEvent (
    ContractNumber VARCHAR(25) NOT NULL,
    EventSequenceNo INTEGER NOT NULL,
    EventTypeCode VARCHAR(25) NOT NULL,
    EventEffectiveDate DATE NOT NULL,
    EventAmount NUMERIC(12, 2),
    EventAttributesJSON JSONB,
    CONSTRAINT PK_AHPolicyEvent PRIMARY KEY (ContractNumber, EventSequenceNo, EventEffectiveDate),
    CONSTRAINT FK_AHPolicyEvent_AHPolicy FOREIGN KEY (ContractNumber)
        REFERENCES AHPolicy (ContractNumber)
) PARTITION BY RANGE (EventEffectiveDate);

CREATE TABLE AHPolicyEvent_2024 PARTITION OF AHPolicyEvent
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE AHPolicyEvent_2025 PARTITION OF AHPolicyEvent
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE AHPolicyEvent_2026 PARTITION OF AHPolicyEvent
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE AHPolicyEvent_Default PARTITION OF AHPolicyEvent DEFAULT;

CREATE TABLE LifePolicy (
    ContractNumber VARCHAR(25) NOT NULL,
    InvestmentCode VARCHAR(30),
    DeclaredSourceCode VARCHAR(30),
    InterestType VARCHAR(30),
    Principal NUMERIC(12, 2),
    InterestRate NUMERIC(6, 3),
    AccruedInterest NUMERIC(12, 2),
    BillingCode VARCHAR(30),
    PaidToDate DATE,
    LastActivityDate DATE,
    LegalLastName VARCHAR(50),
    LegalFirstName VARCHAR(50),
    LegalMiddleInitial CHAR(1),
    LegalNameChangeReason VARCHAR(30),
    CashValue NUMERIC(12, 2),
    Mortality NUMERIC(6, 3),
    DividendOptionCode VARCHAR(25),
    CONSTRAINT PK_LifePolicy PRIMARY KEY (ContractNumber),
    CONSTRAINT FK_LifePolicy_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE LifePolicyEvent (
    ContractNumber VARCHAR(25) NOT NULL,
    EventSequenceNo INTEGER NOT NULL,
    EventTypeCode VARCHAR(25) NOT NULL,
    EventEffectiveDate DATE NOT NULL,
    EventAmount NUMERIC(12, 2),
    EventAttributesJSON JSONB,
    CONSTRAINT PK_LifePolicyEvent PRIMARY KEY (ContractNumber, EventSequenceNo, EventEffectiveDate),
    CONSTRAINT FK_LifePolicyEvent_LifePolicy FOREIGN KEY (ContractNumber)
        REFERENCES LifePolicy (ContractNumber)
) PARTITION BY RANGE (EventEffectiveDate);

CREATE TABLE LifePolicyEvent_2024 PARTITION OF LifePolicyEvent
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE LifePolicyEvent_2025 PARTITION OF LifePolicyEvent
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE LifePolicyEvent_2026 PARTITION OF LifePolicyEvent
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE LifePolicyEvent_Default PARTITION OF LifePolicyEvent DEFAULT;

CREATE TABLE ContractBenefit (
    ContractNumber VARCHAR(25) NOT NULL,
    LineOfBusiness VARCHAR(20) NOT NULL,
    SeriesName VARCHAR(50) NOT NULL,
    PlanName VARCHAR(50) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    PolicyCountContribution INTEGER,
    CONSTRAINT PK_ContractBenefit PRIMARY KEY (ContractNumber, RiderName),
    CONSTRAINT FK_ContractBenefit_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber),
    CONSTRAINT FK_ContractBenefit_ProductRider FOREIGN KEY (LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ProductRider_h (LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE AHBenefit (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    DailyBenefitAmount NUMERIC(12, 2),
    CoinsurancePct NUMERIC(5, 2),
    BenefitScheduleJSON JSONB,
    CONSTRAINT PK_AHBenefit PRIMARY KEY (ContractNumber, RiderName),
    CONSTRAINT FK_AHBenefit_ContractBenefit FOREIGN KEY (ContractNumber, RiderName)
        REFERENCES ContractBenefit (ContractNumber, RiderName)
);

CREATE TABLE LifeBenefit (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    FaceAmount NUMERIC(12, 2),
    ReinsuranceTreatyCode VARCHAR(25),
    ValuationMortalityTableCode VARCHAR(25),
    CONSTRAINT PK_LifeBenefit PRIMARY KEY (ContractNumber, RiderName),
    CONSTRAINT FK_LifeBenefit_ContractBenefit FOREIGN KEY (ContractNumber, RiderName)
        REFERENCES ContractBenefit (ContractNumber, RiderName)
);

CREATE TABLE LifeFinancial (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    NetSinglePremiumAmount NUMERIC(12, 2),
    FundAccumulationValue NUMERIC(12, 2),
    SurrenderChargeAmount NUMERIC(12, 2),
    CONSTRAINT PK_LifeFinancial PRIMARY KEY (ContractNumber, RiderName),
    CONSTRAINT FK_LifeFinancial_LifeBenefit FOREIGN KEY (ContractNumber, RiderName)
        REFERENCES LifeBenefit (ContractNumber, RiderName)
);

CREATE TABLE ContractPremium (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    PremiumCode VARCHAR(15) NOT NULL,
    AppSignDate DATE NOT NULL,
    AnnualizedPremium NUMERIC(12, 2),
    ProcessDate DATE,
    CONSTRAINT PK_ContractPremium PRIMARY KEY (ContractNumber, RiderName, PremiumCode, AppSignDate),
    CONSTRAINT FK_ContractPremium_Benefit FOREIGN KEY (ContractNumber, RiderName)
        REFERENCES ContractBenefit (ContractNumber, RiderName)
);

CREATE TABLE AHPremium (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    PremiumCode VARCHAR(15) NOT NULL,
    AppSignDate DATE NOT NULL,
    ModalPremiumFactor NUMERIC(6, 4),
    OccupationClassCode VARCHAR(15),
    CONSTRAINT PK_AHPremium PRIMARY KEY (ContractNumber, RiderName, PremiumCode, AppSignDate),
    CONSTRAINT FK_AHPremium_ContractPremium FOREIGN KEY (ContractNumber, RiderName, PremiumCode, AppSignDate)
        REFERENCES ContractPremium (ContractNumber, RiderName, PremiumCode, AppSignDate)
);

CREATE TABLE LifePremium (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    PremiumCode VARCHAR(15) NOT NULL,
    AppSignDate DATE NOT NULL,
    TargetPremiumAmount NUMERIC(12, 2),
    GuidelineLevelPremiumAmount NUMERIC(12, 2),
    BillingModeFactor NUMERIC(6, 4),
    WaiverOfPremiumRate NUMERIC(6, 4),
    CONSTRAINT PK_LifePremium PRIMARY KEY (ContractNumber, RiderName, PremiumCode, AppSignDate),
    CONSTRAINT FK_LifePremium_ContractPremium FOREIGN KEY (ContractNumber, RiderName, PremiumCode, AppSignDate)
        REFERENCES ContractPremium (ContractNumber, RiderName, PremiumCode, AppSignDate)
);

CREATE TABLE Premium_MgmtContract (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    PremiumCode VARCHAR(15) NOT NULL,
    AppSignDate DATE NOT NULL,
    ManagerContractID INTEGER NOT NULL,
    Amount NUMERIC(12, 2),
    CommissionRate NUMERIC(6, 3),
    CommissionScheduleCode VARCHAR(20),
    CONSTRAINT PK_Premium_MgmtContract PRIMARY KEY (
        ContractNumber, RiderName, PremiumCode, AppSignDate, ManagerContractID
    ),
    CONSTRAINT FK_PremMgmt_ContractPremium FOREIGN KEY (ContractNumber, RiderName, PremiumCode, AppSignDate)
        REFERENCES ContractPremium (ContractNumber, RiderName, PremiumCode, AppSignDate),
    CONSTRAINT FK_PremMgmt_ManagerContract FOREIGN KEY (ManagerContractID)
        REFERENCES ManagerContract (ManagerContractID)
);

CREATE TABLE CoordPosition_ProductionAsset (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    PremiumCode VARCHAR(15) NOT NULL,
    AppSignDate DATE NOT NULL,
    ProdChainID INTEGER NOT NULL,
    ProductionCreditSplitPercentage NUMERIC(6, 3),
    CONSTRAINT PK_CoordPosition_ProductionAsset PRIMARY KEY (
        ContractNumber, RiderName, PremiumCode, AppSignDate, ProdChainID
    ),
    CONSTRAINT FK_CoordProdAsset_Premium FOREIGN KEY (ContractNumber, RiderName, PremiumCode, AppSignDate)
        REFERENCES ContractPremium (ContractNumber, RiderName, PremiumCode, AppSignDate),
    CONSTRAINT FK_CoordProdAsset_ProdChain FOREIGN KEY (ProdChainID)
        REFERENCES CoordPositionProdChain (ProdChainID)
);

CREATE TABLE ContractingPartyRole (
    Role VARCHAR(25) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_ContractingPartyRole PRIMARY KEY (Role)
);

CREATE TABLE ContractingPartyInRole (
    ContractNumber VARCHAR(25) NOT NULL,
    CustomerID INTEGER NOT NULL,
    Role VARCHAR(25) NOT NULL,
    EffectiveDate DATE,
    CONSTRAINT PK_ContractingPartyInRole PRIMARY KEY (ContractNumber, CustomerID, Role),
    CONSTRAINT FK_CPIR_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber),
    CONSTRAINT FK_CPIR_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_CPIR_Role FOREIGN KEY (Role)
        REFERENCES ContractingPartyRole (Role)
);

CREATE TABLE BenefitForBenefitingParty (
    ContractNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    CustomerID INTEGER NOT NULL,
    Role VARCHAR(25) NOT NULL,
    BeneficiarySharePct NUMERIC(5, 2),
    CONSTRAINT PK_BenefitForBenefitingParty PRIMARY KEY (ContractNumber, RiderName, CustomerID, Role),
    CONSTRAINT FK_BFBP_ContractBenefit FOREIGN KEY (ContractNumber, RiderName)
        REFERENCES ContractBenefit (ContractNumber, RiderName),
    CONSTRAINT FK_BFBP_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_BFBP_Role FOREIGN KEY (Role)
        REFERENCES ContractingPartyRole (Role)
);

CREATE TABLE Invoice (
    InvoiceNumber VARCHAR(25) NOT NULL,
    BillingAccountID INTEGER NOT NULL,
    CustomerID INTEGER,
    PaidDate DATE,
    DueDate DATE,
    RunDate DATE,
    CONSTRAINT PK_Invoice PRIMARY KEY (InvoiceNumber, BillingAccountID),
    CONSTRAINT FK_Invoice_BillingAccount FOREIGN KEY (BillingAccountID)
        REFERENCES BillingAccount_h (BillingAccountID),
    CONSTRAINT FK_Invoice_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE InvoiceDetail (
    InvoiceNumber VARCHAR(25) NOT NULL,
    BillingAccountID INTEGER NOT NULL,
    InvoiceLineNumber INTEGER NOT NULL,
    ContractNumber VARCHAR(25) NOT NULL,
    DetailID VARCHAR(20),
    ConversionPendingFlag BOOLEAN,
    PaidAheadFlag BOOLEAN,
    PremiumSubTotal NUMERIC(12, 2),
    CONSTRAINT PK_InvoiceDetail PRIMARY KEY (InvoiceNumber, BillingAccountID, InvoiceLineNumber),
    CONSTRAINT FK_InvoiceDetail_Invoice FOREIGN KEY (InvoiceNumber, BillingAccountID)
        REFERENCES Invoice (InvoiceNumber, BillingAccountID),
    CONSTRAINT FK_InvoiceDetail_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber)
);

CREATE TABLE InvoiceDetailActivity (
    InvoiceNumber VARCHAR(25) NOT NULL,
    BillingAccountID INTEGER NOT NULL,
    InvoiceLineNumber INTEGER NOT NULL,
    ActivitySequenceNo INTEGER NOT NULL,
    ActivityTypeCode VARCHAR(25) NOT NULL,
    ActivityDate DATE NOT NULL,
    ActivityAmount NUMERIC(12, 2),
    CONSTRAINT PK_InvoiceDetailActivity PRIMARY KEY (
        InvoiceNumber, BillingAccountID, InvoiceLineNumber, ActivitySequenceNo, ActivityDate
    ),
    CONSTRAINT FK_InvDetActivity_Detail FOREIGN KEY (InvoiceNumber, BillingAccountID, InvoiceLineNumber)
        REFERENCES InvoiceDetail (InvoiceNumber, BillingAccountID, InvoiceLineNumber)
) PARTITION BY RANGE (ActivityDate);

CREATE TABLE InvoiceDetailActivity_2024 PARTITION OF InvoiceDetailActivity
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE InvoiceDetailActivity_2025 PARTITION OF InvoiceDetailActivity
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE InvoiceDetailActivity_2026 PARTITION OF InvoiceDetailActivity
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE InvoiceDetailActivity_Default PARTITION OF InvoiceDetailActivity DEFAULT;

CREATE TABLE InvoiceGrouping (
    InvoiceNumber VARCHAR(25) NOT NULL,
    BillingAccountID INTEGER NOT NULL,
    GroupingCode VARCHAR(25) NOT NULL,
    GroupDescription VARCHAR(100),
    CONSTRAINT PK_InvoiceGrouping PRIMARY KEY (InvoiceNumber, BillingAccountID, GroupingCode),
    CONSTRAINT FK_InvoiceGrouping_Invoice FOREIGN KEY (InvoiceNumber, BillingAccountID)
        REFERENCES Invoice (InvoiceNumber, BillingAccountID)
);

CREATE TABLE Remittance (
    RemittanceID INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    ContractNumber VARCHAR(25) NOT NULL,
    FinancialInstitutionID INTEGER NOT NULL,
    CustomerID INTEGER,
    PaymentInstrumentID INTEGER,
    RemittanceFreq VARCHAR(30),
    RemittanceDate DATE NOT NULL,
    PaymentMethod VARCHAR(30),
    PaymentDate DATE,
    RemittanceAmount NUMERIC(12, 2),
    CONSTRAINT PK_Remittance PRIMARY KEY (RemittanceID),
    CONSTRAINT FK_Remittance_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber),
    CONSTRAINT FK_Remittance_FinInst FOREIGN KEY (FinancialInstitutionID)
        REFERENCES FinancialInstitution (FinancialInstitutionID),
    CONSTRAINT FK_Remittance_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_Remittance_PaymentInst FOREIGN KEY (PaymentInstrumentID)
        REFERENCES PaymentInstrument (PaymentInstrumentID)
);

CREATE TABLE BillingAccount_Remittance (
    BillingAccountID INTEGER NOT NULL,
    RemittanceID INTEGER NOT NULL,
    AllocatedAmount NUMERIC(12, 2),
    CONSTRAINT PK_BillingAccount_Remittance PRIMARY KEY (BillingAccountID, RemittanceID),
    CONSTRAINT FK_BAcctRemit_BillingAccount FOREIGN KEY (BillingAccountID)
        REFERENCES BillingAccount_h (BillingAccountID),
    CONSTRAINT FK_BAcctRemit_Remittance FOREIGN KEY (RemittanceID)
        REFERENCES Remittance (RemittanceID)
);

CREATE TABLE Claim (
    ClaimNumber VARCHAR(25) NOT NULL,
    ClaimDate DATE NOT NULL,
    SettlementDate DATE,
    WellnessEligibilityDate DATE,
    ClaimStatusCode VARCHAR(20),
    TotalClaimedAmount NUMERIC(12, 2),
    TotalPaidAmount NUMERIC(12, 2),
    CONSTRAINT PK_Claim PRIMARY KEY (ClaimNumber)
);

CREATE TABLE ClaimNote (
    ClaimNumber VARCHAR(25) NOT NULL,
    NoteSequenceNo INTEGER NOT NULL,
    ContractNumber VARCHAR(25),
    AuthorAssociateID INTEGER,
    CreatedTimestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    NoteBody TEXT NOT NULL,
    ExtractedEntities JSONB,
    NoteSearchVector TSVECTOR,
    CONSTRAINT PK_ClaimNote PRIMARY KEY (ClaimNumber, NoteSequenceNo),
    CONSTRAINT FK_ClaimNote_Claim FOREIGN KEY (ClaimNumber)
        REFERENCES Claim (ClaimNumber),
    CONSTRAINT FK_ClaimNote_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber),
    CONSTRAINT FK_ClaimNote_Associate FOREIGN KEY (AuthorAssociateID)
        REFERENCES Associate_h (AssociateID)
);

CREATE TABLE ClaimImage (
    DocumentID VARCHAR(20) NOT NULL,
    ClaimNumber VARCHAR(25) NOT NULL,
    CONSTRAINT PK_ClaimImage PRIMARY KEY (DocumentID, ClaimNumber),
    CONSTRAINT FK_ClaimImage_Document FOREIGN KEY (DocumentID)
        REFERENCES DocumentArtifact (DocumentID),
    CONSTRAINT FK_ClaimImage_Claim FOREIGN KEY (ClaimNumber)
        REFERENCES Claim (ClaimNumber)
);

CREATE TABLE Claimant_Participant (
    ContractNumber VARCHAR(25) NOT NULL,
    ClaimNumber VARCHAR(25) NOT NULL,
    ClaimantCustomerID INTEGER NOT NULL,
    ParticipantCustomerID INTEGER NOT NULL,
    CONSTRAINT PK_Claimant_Participant PRIMARY KEY (ContractNumber, ClaimNumber),
    CONSTRAINT FK_ClaimantPart_Claim FOREIGN KEY (ClaimNumber)
        REFERENCES Claim (ClaimNumber),
    CONSTRAINT FK_ClaimantPart_Contract FOREIGN KEY (ContractNumber)
        REFERENCES Contract_h (ContractNumber),
    CONSTRAINT FK_ClaimantPart_Claimant FOREIGN KEY (ClaimantCustomerID)
        REFERENCES Customer (CustomerID),
    CONSTRAINT FK_ClaimantPart_Participant FOREIGN KEY (ParticipantCustomerID)
        REFERENCES Customer (CustomerID)
);

CREATE TABLE ClaimantImage (
    DocumentID VARCHAR(20) NOT NULL,
    ContractNumber VARCHAR(25) NOT NULL,
    ClaimNumber VARCHAR(25) NOT NULL,
    DatePending DATE,
    CONSTRAINT PK_ClaimantImage PRIMARY KEY (DocumentID, ContractNumber, ClaimNumber),
    CONSTRAINT FK_ClaimantImage_Document FOREIGN KEY (DocumentID)
        REFERENCES DocumentArtifact (DocumentID),
    CONSTRAINT FK_ClaimantImage_ClaimantPart FOREIGN KEY (ContractNumber, ClaimNumber)
        REFERENCES Claimant_Participant (ContractNumber, ClaimNumber)
);

CREATE TABLE ClaimEvent (
    ClaimNumber VARCHAR(25) NOT NULL,
    FinancialInstitutionID INTEGER NOT NULL,
    EventSequenceNo INTEGER NOT NULL,
    EventTypeCode VARCHAR(25) NOT NULL,
    EventDate DATE NOT NULL,
    PayoutAmount NUMERIC(12, 2),
    CONSTRAINT PK_ClaimEvent PRIMARY KEY (
        ClaimNumber, FinancialInstitutionID, EventSequenceNo, EventDate
    ),
    CONSTRAINT FK_ClaimEvent_Claim FOREIGN KEY (ClaimNumber)
        REFERENCES Claim (ClaimNumber),
    CONSTRAINT FK_ClaimEvent_FinInst FOREIGN KEY (FinancialInstitutionID)
        REFERENCES FinancialInstitution (FinancialInstitutionID)
) PARTITION BY RANGE (EventDate);

CREATE TABLE ClaimEvent_2024 PARTITION OF ClaimEvent
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE ClaimEvent_2025 PARTITION OF ClaimEvent
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE ClaimEvent_2026 PARTITION OF ClaimEvent
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE ClaimEvent_Default PARTITION OF ClaimEvent DEFAULT;

CREATE TABLE Coverage_Claim (
    ContractNumber VARCHAR(25) NOT NULL,
    ClaimNumber VARCHAR(25) NOT NULL,
    RiderName VARCHAR(50) NOT NULL,
    CoveredBenefitAmount NUMERIC(12, 2),
    CONSTRAINT PK_Coverage_Claim PRIMARY KEY (ContractNumber, ClaimNumber, RiderName),
    CONSTRAINT FK_CoverageClaim_ClaimantPart FOREIGN KEY (ContractNumber, ClaimNumber)
        REFERENCES Claimant_Participant (ContractNumber, ClaimNumber),
    CONSTRAINT FK_CoverageClaim_ContractBenefit FOREIGN KEY (ContractNumber, RiderName)
        REFERENCES ContractBenefit (ContractNumber, RiderName)
);

CREATE INDEX idx_document_artifact_metadata_gin ON DocumentArtifact USING GIN (ExtractedMetadata);
CREATE INDEX idx_document_artifact_search_gin ON DocumentArtifact USING GIN (SearchVector);
CREATE INDEX idx_claim_note_entities_gin ON ClaimNote USING GIN (ExtractedEntities);
CREATE INDEX idx_claim_note_search_gin ON ClaimNote USING GIN (NoteSearchVector);

CREATE INDEX idx_contract_account ON Contract_h (AccountID);
CREATE INDEX idx_contract_productplan ON Contract_h (LineOfBusiness, SeriesName, PlanName);
CREATE INDEX idx_invoicedetail_contract ON InvoiceDetail (ContractNumber);
CREATE INDEX idx_acctmember_customer ON Account_Member (CustomerID);
CREATE INDEX idx_cpir_customer ON ContractingPartyInRole (CustomerID);
CREATE INDEX idx_claimant_claim ON Claimant_Participant (ClaimNumber);
CREATE INDEX idx_claimant_customer ON Claimant_Participant (ClaimantCustomerID);
CREATE INDEX idx_mgrcontract_parent ON ManagerContract (ParentManagerContractID);
CREATE INDEX idx_premmgmt_mgrcontract ON Premium_MgmtContract (ManagerContractID);

CREATE INDEX idx_invoice_unpaid
    ON Invoice (BillingAccountID, DueDate)
    WHERE PaidDate IS NULL;

CREATE INDEX idx_claim_open
    ON Claim (ClaimDate, ClaimNumber)
    WHERE SettlementDate IS NULL;

CREATE INDEX idx_invoice_bacct_rundate ON Invoice (BillingAccountID, RunDate);
CLUSTER Invoice USING idx_invoice_bacct_rundate;

CREATE INDEX idx_contractpremium_contract_signdate ON ContractPremium (ContractNumber, AppSignDate);
CLUSTER ContractPremium USING idx_contractpremium_contract_signdate;

CREATE INDEX idx_claim_date_status ON Claim (ClaimDate, ClaimStatusCode);
CLUSTER Claim USING idx_claim_date_status;

CREATE MATERIALIZED VIEW mv_AccountBillingSummary AS
SELECT
    a.AccountID,
    a.AccountName,
    a.CompanyCode,
    COALESCE(SUM(cp.AnnualizedPremium), 0.00) AS AnnualizedPremium,
    COUNT(DISTINCT CASE WHEN i.PaidDate IS NULL THEN i.InvoiceNumber END) AS NoOutstandingInvoices,
    MAX(i.PaidDate) AS LastInvoicePaidDate,
    MAX(CASE WHEN i.PaidDate IS NOT NULL THEN i.DueDate END) AS LastInvoicePaidDueDate,
    MAX(i.RunDate) AS LastInvoiceGenDate,
    COUNT(DISTINCT i.InvoiceNumber) AS LastBillCount
FROM Account_h a
LEFT JOIN Contract_h c
    ON c.AccountID = a.AccountID
LEFT JOIN ContractBenefit cb
    ON cb.ContractNumber = c.ContractNumber
LEFT JOIN ContractPremium cp
    ON cp.ContractNumber = cb.ContractNumber
   AND cp.RiderName = cb.RiderName
LEFT JOIN Account_BillingAccount aba
    ON aba.AccountID = a.AccountID
LEFT JOIN Invoice i
    ON i.BillingAccountID = aba.BillingAccountID
GROUP BY a.AccountID, a.AccountName, a.CompanyCode;

CREATE UNIQUE INDEX idx_mv_acct_billing_summary_pk
    ON mv_AccountBillingSummary (AccountID);

REFRESH MATERIALIZED VIEW CONCURRENTLY mv_AccountBillingSummary;

CREATE MATERIALIZED VIEW mv_ProductClaimRiskSummary AS
WITH contract_premiums AS (
    SELECT
        ContractNumber,
        COALESCE(SUM(AnnualizedPremium), 0.00) AS TotalAnnualizedPremium
    FROM ContractPremium
    GROUP BY ContractNumber
),
contract_claims AS (
    SELECT
        cp.ContractNumber,
        COUNT(DISTINCT cl.ClaimNumber) AS ClaimCount,
        COALESCE(SUM(cl.TotalClaimedAmount), 0.00) AS TotalClaimedAmount,
        COALESCE(SUM(cl.TotalPaidAmount), 0.00) AS TotalPaidAmount
    FROM Claimant_Participant cp
    JOIN Claim cl
        ON cl.ClaimNumber = cp.ClaimNumber
    GROUP BY cp.ContractNumber
)
SELECT
    c.LineOfBusiness,
    c.SeriesName,
    c.PlanName,
    COALESCE(c.StatutoryStateCode, 'NA') AS StatutoryStateCode,
    COUNT(DISTINCT c.ContractNumber) AS PolicyCount,
    COALESCE(SUM(p.TotalAnnualizedPremium), 0.00) AS TotalAnnualizedPremium,
    COALESCE(SUM(cl.ClaimCount), 0) AS TotalClaimCount,
    COALESCE(SUM(cl.TotalClaimedAmount), 0.00) AS TotalClaimedAmount,
    COALESCE(SUM(cl.TotalPaidAmount), 0.00) AS TotalPaidAmount
FROM Contract_h c
LEFT JOIN contract_premiums p
    ON p.ContractNumber = c.ContractNumber
LEFT JOIN contract_claims cl
    ON cl.ContractNumber = c.ContractNumber
GROUP BY
    c.LineOfBusiness,
    c.SeriesName,
    c.PlanName,
    COALESCE(c.StatutoryStateCode, 'NA');

CREATE UNIQUE INDEX idx_mv_product_claim_risk_pk
    ON mv_ProductClaimRiskSummary (LineOfBusiness, SeriesName, PlanName, StatutoryStateCode);

REFRESH MATERIALIZED VIEW CONCURRENTLY mv_ProductClaimRiskSummary;
