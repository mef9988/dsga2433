CREATE TABLE CompanyCode (
    CompanyCode CHAR(10) NOT NULL,
    CompanyName CHAR(10),
    LegacyCompanyNo CHAR(10),
    PRIMARY KEY (CompanyCode)
);

CREATE TABLE GeoCode (
    GeoCode CHAR(10) NOT NULL,
    PRIMARY KEY (GeoCode)
);

CREATE TABLE Level (
    Level CHAR(10) NOT NULL,
    LevelName CHAR(10),
    LevelAbbreviation CHAR(10),
    PRIMARY KEY (Level)
);

CREATE TABLE State (
    StateCode CHAR(10) NOT NULL,
    StateName CHAR(10),
    PRIMARY KEY (StateCode)
);

CREATE TABLE County (
    CountyCode CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    CountyName CHAR(10),
    PRIMARY KEY (CountyCode, StateCode),
    FOREIGN KEY (StateCode) REFERENCES State (StateCode)
);

CREATE TABLE CountyZipCode (
    ZipCode CHAR(10) NOT NULL,
    CountyCode CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    PRIMARY KEY (ZipCode, CountyCode, StateCode),
    FOREIGN KEY (CountyCode, StateCode) REFERENCES County (CountyCode, StateCode)
);

CREATE TABLE GovernmentAgency (
    AgencyID CHAR(10) NOT NULL,
    AgencyName CHAR(10),
    AgencyAddress1 CHAR(10),
    AgencyAddress2 CHAR(10),
    AgencyCity CHAR(10),
    AgencyState CHAR(10),
    AgencyZip CHAR(10),
    PRIMARY KEY (AgencyID)
);

CREATE TABLE GovAgencyDefinition (
    AgencyID CHAR(10) NOT NULL,
    DefinitionCode CHAR(10) NOT NULL,
    PRIMARY KEY (AgencyID, DefinitionCode),
    FOREIGN KEY (AgencyID) REFERENCES GovernmentAgency (AgencyID)
);

CREATE TABLE Product_h (
    LineOfBusiness CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (LineOfBusiness)
);

CREATE TABLE ProductSeries_h (
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (LineOfBusiness, SeriesName),
    FOREIGN KEY (LineOfBusiness) REFERENCES Product_h (LineOfBusiness)
);

CREATE TABLE RateTier (
    SeriesName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    PRIMARY KEY (SeriesName, LineOfBusiness),
    FOREIGN KEY (LineOfBusiness, SeriesName) REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE RenewalQualifierRate (
    SeriesName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    PRIMARY KEY (SeriesName, LineOfBusiness),
    FOREIGN KEY (LineOfBusiness, SeriesName) REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE ProductSeriesGuideline (
    PSGName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (PSGName, LineOfBusiness, SeriesName),
    FOREIGN KEY (LineOfBusiness, SeriesName) REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE ProductPlan_h (
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RatebookLocationCode CHAR(10),
    PlanCode CHAR(10),
    Description CHAR(10),
    Benefit CHAR(10),
    AnnualizedPremium CHAR(10),
    PRIMARY KEY (LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (LineOfBusiness, SeriesName) REFERENCES ProductSeries_h (LineOfBusiness, SeriesName)
);

CREATE TABLE ProductPlan_GovernmentAgency (
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    AgencyID CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PRIMARY KEY (LineOfBusiness, SeriesName, AgencyID, PlanName),
    FOREIGN KEY (LineOfBusiness, SeriesName, PlanName) REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (AgencyID) REFERENCES GovernmentAgency (AgencyID)
);

CREATE TABLE ProductRider_h (
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    RateBookLocationCode CHAR(10),
    Description CHAR(10),
    AnnualizedPremium CHAR(10),
    PRIMARY KEY (LineOfBusiness, SeriesName, PlanName, RiderName),
    FOREIGN KEY (LineOfBusiness, SeriesName, PlanName) REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE ProductPlanGuidelines (
    PPGName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (PPGName, LineOfBusiness, SeriesName, RiderName, PlanName),
    FOREIGN KEY (LineOfBusiness, SeriesName, PlanName, RiderName) REFERENCES ProductRider_h (LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE Customer (
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    CustSalutation CHAR(10),
    CusteMailAddress CHAR(10),
    Gender CHAR(10),
    SSN_TIN CHAR(10),
    SSNType CHAR(10),
    CustomerLegacyID CHAR(10),
    WithholdingCode CHAR(10),
    PreferredLanguage CHAR(10),
    StartDate CHAR(10),
    EndDate CHAR(10),
    PMR_N_Fields CHAR(10),
    PMR_Y_Fields CHAR(10),
    PRIMARY KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE CustomerRelation (
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    RelationLastName CHAR(10) NOT NULL,
    RelationFirstName CHAR(10) NOT NULL,
    RelationMiddleInitial CHAR(10) NOT NULL,
    RelationSuffix CHAR(10) NOT NULL,
    RelationDOB CHAR(10) NOT NULL,
    RelationToCustomer CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB,
        RelationLastName, RelationFirstName, RelationMiddleInitial, RelationSuffix, RelationDOB,
        RelationToCustomer, StartDate
    ),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB),
    FOREIGN KEY (RelationLastName, RelationFirstName, RelationMiddleInitial, RelationSuffix, RelationDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE CustomerAddress (
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    CustAddress1 CHAR(10) NOT NULL,
    CustAddress2 CHAR(10) NOT NULL,
    CustCity CHAR(10) NOT NULL,
    CustState CHAR(10) NOT NULL,
    CustZip CHAR(10) NOT NULL,
    AnnualStartDate CHAR(10) NOT NULL,
    AnnualEndDate CHAR(10),
    PMR_Z_Fields CHAR(10),
    PRIMARY KEY (
        CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB,
        CustAddress1, CustAddress2, CustCity, CustState, CustZip, AnnualStartDate
    ),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE CustomerImage (
    DocumentID CHAR(10) NOT NULL,
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    ImageType CHAR(10),
    ImageFileLocation CHAR(10),
    DateReceived CHAR(10),
    PRIMARY KEY (DocumentID, CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE CustomerAlias (
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    AliasLastName CHAR(10),
    AliasFirstName CHAR(10),
    AliasMiddleInitial CHAR(10),
    AliasSuffix CHAR(10),
    AliasDOB CHAR(10),
    AliasSalutation CHAR(10),
    AliaseMailAddress CHAR(10),
    Gender CHAR(10),
    SSN_TIN CHAR(10),
    SSNType CHAR(10),
    PRIMARY KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE Account_h (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    TaxIDNumber CHAR(10),
    NumberOfEmployees CHAR(10),
    NumberOfEmployeesDate CHAR(10),
    ActivityStatus CHAR(10),
    ActivityStatusDate CHAR(10),
    GroupNumber CHAR(10),
    LegacyFlexID CHAR(10),
    AccountEstablishedDate CHAR(10),
    PlanYearStartDate CHAR(10),
    PlanYearEndDate CHAR(10),
    SubsequentYearStartDate CHAR(10),
    IndustryDescription CHAR(10),
    DualCompanyFlag CHAR(10),
    ComplexAccountFlag CHAR(10),
    StandardIndustryCode CHAR(10),
    AnnualizedPremium CHAR(10),
    NoOutstandingInvoices CHAR(10),
    NoMonthsInactive CHAR(10),
    LastInvoicePaidDate CHAR(10),
    LastInvoicePaidDueDate CHAR(10),
    LastInvoiceGenDate CHAR(10),
    NextInvoiceGenDate CHAR(10),
    LastServiceCallDate CHAR(10),
    LastBillCount CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (CompanyCode) REFERENCES CompanyCode (CompanyCode)
);

CREATE TABLE AcctAdmin (
    AdminLastName CHAR(10) NOT NULL,
    AdminFirstName CHAR(10) NOT NULL,
    AdminMiddleInitial CHAR(10) NOT NULL,
    AdminSuffix CHAR(10) NOT NULL,
    AdminAddress1 CHAR(10) NOT NULL,
    AdminAddress2 CHAR(10) NOT NULL,
    AdminCity CHAR(10) NOT NULL,
    AdminState CHAR(10) NOT NULL,
    AdminZip CHAR(10) NOT NULL,
    Phone CHAR(10),
    FaxNumber CHAR(10),
    PRIMARY KEY (
        AdminLastName, AdminFirstName, AdminMiddleInitial, AdminSuffix,
        AdminAddress1, AdminAddress2, AdminCity, AdminState, AdminZip
    )
);

CREATE TABLE AdminRole (
    AdminRole CHAR(10) NOT NULL,
    AdminDescription CHAR(10),
    PRIMARY KEY (AdminRole)
);

CREATE TABLE Acct_AcctAdmin (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    AdminLastName CHAR(10) NOT NULL,
    AdminFirstName CHAR(10) NOT NULL,
    AdminMiddleInitial CHAR(10) NOT NULL,
    AdminSuffix CHAR(10) NOT NULL,
    AdminAddress1 CHAR(10) NOT NULL,
    AdminAddress2 CHAR(10) NOT NULL,
    AdminCity CHAR(10) NOT NULL,
    AdminState CHAR(10) NOT NULL,
    AdminZip CHAR(10) NOT NULL,
    AdminRole CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode,
        AdminLastName, AdminFirstName, AdminMiddleInitial, AdminSuffix,
        AdminAddress1, AdminAddress2, AdminCity, AdminState, AdminZip,
        AdminRole, StartDate
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (
        AdminLastName, AdminFirstName, AdminMiddleInitial, AdminSuffix,
        AdminAddress1, AdminAddress2, AdminCity, AdminState, AdminZip
    ) REFERENCES AcctAdmin (
        AdminLastName, AdminFirstName, AdminMiddleInitial, AdminSuffix,
        AdminAddress1, AdminAddress2, AdminCity, AdminState, AdminZip
    ),
    FOREIGN KEY (AdminRole) REFERENCES AdminRole (AdminRole)
);

CREATE TABLE AccountRelation (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    MasterAcctName CHAR(10) NOT NULL,
    MasterAcctName2 CHAR(10) NOT NULL,
    MasterAcctAddress1 CHAR(10) NOT NULL,
    MasterAcctAddress2 CHAR(10) NOT NULL,
    MasterAcctCity CHAR(10) NOT NULL,
    MasterAcctState CHAR(10) NOT NULL,
    MasterAcctZip CHAR(10) NOT NULL,
    MasterCompanyCode CHAR(10) NOT NULL,
    RelationshipType CHAR(10) NOT NULL,
    RelationTypeDate CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, CompanyCode, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip,
        MasterAcctName, MasterAcctName2, MasterAcctAddress1, MasterAcctAddress2,
        MasterAcctCity, MasterAcctState, MasterAcctZip, MasterCompanyCode,
        RelationshipType
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (
        MasterAcctName, MasterAcctName2, MasterAcctAddress1, MasterAcctAddress2,
        MasterAcctCity, MasterAcctState, MasterAcctZip, MasterCompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    )
);

CREATE TABLE AccountEligibility (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    EligibilityCode CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    )
);

CREATE TABLE Account_Member (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    FSAContributionAmount CHAR(10),
    CustBAcctDepartment CHAR(10),
    EndDate CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip,
        CustLastName, CustFirstName, CustMiddleInitial, CustDOB,
        StartDate, CustSuffix, CompanyCode
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE AccountLegacyAlias (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    AliasSource CHAR(10) NOT NULL,
    AliasID CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    AliasName CHAR(10),
    AliasAddress1 CHAR(10),
    AliasAddress2 CHAR(10),
    AliasCity CHAR(10),
    AliasState CHAR(10),
    AliasZip CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip,
        AliasSource, AliasID, CompanyCode
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    )
);

CREATE TABLE BillingAccount_h (
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    GroupNumber CHAR(10),
    TaxIDNumber CHAR(10),
    GeoCode CHAR(10),
    OnlineBillingFlag CHAR(10),
    PRIMARY KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (GeoCode) REFERENCES GeoCode (GeoCode)
);

CREATE TABLE Account_BillingAccount (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    RelationshipType CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    AccountType CHAR(10) NOT NULL,
    BillingFrequency CHAR(10),
    NonBillableMonths CHAR(10),
    EnrollmentPeriodLength CHAR(10),
    FSAClaimsReimbursementMethod CHAR(10),
    FSAPlanType CHAR(10),
    FSA_URMCap CHAR(10),
    SpecificationCode CHAR(10),
    RCodeAccountFlag CHAR(10),
    RCodeAssocFlag CHAR(10),
    RCodeCustomerFlag CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode,
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip,
        RelationshipType, StartDate, LineOfBusiness, AccountType
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ) REFERENCES BillingAccount_h (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (LineOfBusiness) REFERENCES Product_h (LineOfBusiness)
);

CREATE TABLE Account_Product (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode,
        LineOfBusiness, SeriesName, PlanName
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (LineOfBusiness, SeriesName, PlanName)
        REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE BAcctAdmin (
    BAcctAdminLastName CHAR(10) NOT NULL,
    BAcctAdminFirstName CHAR(10) NOT NULL,
    BAcctAdminMiddleInitial CHAR(10) NOT NULL,
    BAcctAdminSuffix CHAR(10) NOT NULL,
    BAcctAdminAddress1 CHAR(10) NOT NULL,
    BAcctAdminAddress2 CHAR(10) NOT NULL,
    BAcctAdminCity CHAR(10) NOT NULL,
    BAcctAdminState CHAR(10) NOT NULL,
    BAcctAdminZip CHAR(10) NOT NULL,
    Phone CHAR(10),
    FaxNumber CHAR(10),
    PRIMARY KEY (
        BAcctAdminLastName, BAcctAdminFirstName, BAcctAdminMiddleInitial, BAcctAdminSuffix,
        BAcctAdminAddress1, BAcctAdminAddress2, BAcctAdminCity, BAcctAdminState, BAcctAdminZip
    )
);

CREATE TABLE BAcct_BAcctAdmin (
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    BAcctAdminLastName CHAR(10) NOT NULL,
    BAcctAdminFirstName CHAR(10) NOT NULL,
    BAcctAdminMiddleInitial CHAR(10) NOT NULL,
    BAcctAdminSuffix CHAR(10) NOT NULL,
    BAcctAdminAddress1 CHAR(10) NOT NULL,
    BAcctAdminAddress2 CHAR(10) NOT NULL,
    BAcctAdminCity CHAR(10) NOT NULL,
    BAcctAdminState CHAR(10) NOT NULL,
    BAcctAdminZip CHAR(10) NOT NULL,
    AdminRole CHAR(10) NOT NULL,
    PRIMARY KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip,
        BAcctAdminLastName, BAcctAdminFirstName, BAcctAdminMiddleInitial, BAcctAdminSuffix,
        BAcctAdminAddress1, BAcctAdminAddress2, BAcctAdminCity, BAcctAdminState, BAcctAdminZip,
        AdminRole
    ),
    FOREIGN KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ) REFERENCES BillingAccount_h (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (
        BAcctAdminLastName, BAcctAdminFirstName, BAcctAdminMiddleInitial, BAcctAdminSuffix,
        BAcctAdminAddress1, BAcctAdminAddress2, BAcctAdminCity, BAcctAdminState, BAcctAdminZip
    ) REFERENCES BAcctAdmin (
        BAcctAdminLastName, BAcctAdminFirstName, BAcctAdminMiddleInitial, BAcctAdminSuffix,
        BAcctAdminAddress1, BAcctAdminAddress2, BAcctAdminCity, BAcctAdminState, BAcctAdminZip
    ),
    FOREIGN KEY (AdminRole) REFERENCES AdminRole (AdminRole)
);

CREATE TABLE BillingAccountEligibility (
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    EligibilityCode CHAR(10),
    PRIMARY KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ) REFERENCES BillingAccount_h (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    )
);

CREATE TABLE Associate_h (
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    TenureDate CHAR(10),
    PRIMARY KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE Associate_Customer (
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    BeneficiaryRole CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    CommissionSplitPct CHAR(10),
    EndDate CHAR(10),
    PRIMARY KEY (
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB,
        CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB,
        BeneficiaryRole, StartDate
    ),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE AssociateRole (
    Role CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (Role)
);

CREATE TABLE Employee (
    EmployeeID CHAR(10) NOT NULL,
    EmpLastName CHAR(10),
    EmpFirstName CHAR(10),
    EmpMiddleInitial CHAR(10),
    EmpAddress1 CHAR(10),
    EmpAddress2 CHAR(10),
    EmpCity CHAR(10),
    EmpState CHAR(10),
    EmpZip CHAR(10),
    PRIMARY KEY (EmployeeID)
);

CREATE TABLE PhoneType (
    PhoneType CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (PhoneType)
);

CREATE TABLE AssocPhone (
    PhoneType CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    PhoneNumber CHAR(10),
    PRIMARY KEY (PhoneType, AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB),
    FOREIGN KEY (PhoneType) REFERENCES PhoneType (PhoneType),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE Territory (
    TerritoryName CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (TerritoryName, StartDate)
);

CREATE TABLE TerritoryCoordinator (
    TerritoryName CHAR(10) NOT NULL,
    EmployeeID CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    Level CHAR(10),
    EndDate CHAR(10),
    PRIMARY KEY (TerritoryName, EmployeeID, StartDate),
    FOREIGN KEY (TerritoryName, StartDate) REFERENCES Territory (TerritoryName, StartDate),
    FOREIGN KEY (EmployeeID) REFERENCES Employee (EmployeeID),
    FOREIGN KEY (Level) REFERENCES Level (Level)
);

CREATE TABLE StateOperation (
    StateOperationName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (StateOperationName, TerritoryName, StartDate),
    FOREIGN KEY (TerritoryName, StartDate) REFERENCES Territory (TerritoryName, StartDate)
);

CREATE TABLE StateOperationDivision (
    StateOperationDivisionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, StartDate),
    FOREIGN KEY (StateOperationName, TerritoryName, StartDate)
        REFERENCES StateOperation (StateOperationName, TerritoryName, StartDate),
    FOREIGN KEY (StateCode) REFERENCES State (StateCode)
);

CREATE TABLE StateRole (
    Role CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (Role)
);

CREATE TABLE StateCoordinators (
    StateOperationDivisionName CHAR(10) NOT NULL,
    Role CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        StateOperationDivisionName, Role, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, StartDate)
        REFERENCES StateOperationDivision (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, StartDate),
    FOREIGN KEY (Role) REFERENCES StateRole (Role),
    FOREIGN KEY (Level) REFERENCES Level (Level),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE StateAssistant (
    Role CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    AdminName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    PhoneNumber CHAR(10),
    EmailAddress CHAR(10),
    PRIMARY KEY (
        Role, StateOperationDivisionName, AdminName, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (
        StateOperationDivisionName, Role, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ) REFERENCES StateCoordinators (
        StateOperationDivisionName, Role, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    )
);

CREATE TABLE Region (
    RegionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ),
    FOREIGN KEY (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, StartDate)
        REFERENCES StateOperationDivision (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, StartDate)
);

CREATE TABLE Region_ZipCode (
    RegionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    ZipCode CHAR(10) NOT NULL,
    CountyCode CHAR(10) NOT NULL,
    PRIMARY KEY (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate,
        ZipCode, CountyCode
    ),
    FOREIGN KEY (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ) REFERENCES Region (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ),
    FOREIGN KEY (ZipCode, CountyCode, StateCode)
        REFERENCES CountyZipCode (ZipCode, CountyCode, StateCode)
);

CREATE TABLE RegionRole (
    Role CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (Role)
);

CREATE TABLE RegionalCoordinators (
    RegionName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    Role CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        RegionName, StateOperationDivisionName, Role, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ) REFERENCES Region (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ),
    FOREIGN KEY (Role) REFERENCES RegionRole (Role),
    FOREIGN KEY (Level) REFERENCES Level (Level),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE RegionAssistant (
    Role CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    AdminName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    PhoneNumber CHAR(10),
    EmailAddress CHAR(10),
    PRIMARY KEY (
        Role, RegionName, AdminName, StateOperationDivisionName, TerritoryName,
        StateOperationName, StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (
        RegionName, StateOperationDivisionName, Role, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ) REFERENCES RegionalCoordinators (
        RegionName, StateOperationDivisionName, Role, TerritoryName, StateOperationName,
        StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    )
);

CREATE TABLE District (
    DistrictName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ),
    FOREIGN KEY (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ) REFERENCES Region (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    )
);

CREATE TABLE DistrictRole (
    Role CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (Role)
);

CREATE TABLE DistrictCoordinators (
    DistrictName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    Role CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        DistrictName, RegionName, Role, StateOperationDivisionName, TerritoryName,
        StateOperationName, StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ) REFERENCES District (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ),
    FOREIGN KEY (Role) REFERENCES DistrictRole (Role),
    FOREIGN KEY (Level) REFERENCES Level (Level),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE DistrictAssistant (
    Role CHAR(10) NOT NULL,
    DistrictName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    AdminName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    PhoneNumber CHAR(10),
    EmailAddress CHAR(10),
    PRIMARY KEY (
        Role, DistrictName, RegionName, AdminName, StateOperationDivisionName,
        TerritoryName, StateOperationName, StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (
        DistrictName, RegionName, Role, StateOperationDivisionName, TerritoryName,
        StateOperationName, StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ) REFERENCES DistrictCoordinators (
        DistrictName, RegionName, Role, StateOperationDivisionName, TerritoryName,
        StateOperationName, StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    )
);

CREATE TABLE ASC_Coordinator (
    DistrictName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        DistrictName, RegionName, StateOperationDivisionName, TerritoryName,
        StateOperationName, StateCode, Level, StartDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB
    ),
    FOREIGN KEY (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ) REFERENCES District (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ),
    FOREIGN KEY (Level) REFERENCES Level (Level),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE CoordPositionProdChain (
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    DistrictName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    EndDate CHAR(10),
    PRIMARY KEY (
        TerritoryName, StateOperationName, StateOperationDivisionName,
        RegionName, DistrictName, StateCode, StartDate
    ),
    FOREIGN KEY (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ) REFERENCES District (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    )
);

CREATE TABLE Contest (
    ContestName CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    Prize CHAR(10),
    PrizeAmount CHAR(10),
    EndDate CHAR(10),
    PRIMARY KEY (ContestName, StartDate)
);

CREATE TABLE ContestCriteria (
    ContestName CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    Criteria CHAR(10) NOT NULL,
    Threshold CHAR(10),
    PRIMARY KEY (ContestName, StartDate, Criteria),
    FOREIGN KEY (ContestName, StartDate) REFERENCES Contest (ContestName, StartDate)
);

CREATE TABLE Territory_Contest (
    TerritoryName CHAR(10) NOT NULL,
    TerritoryStartDate CHAR(10) NOT NULL,
    ContestName CHAR(10) NOT NULL,
    ContestStartDate CHAR(10) NOT NULL,
    PRIMARY KEY (TerritoryName, TerritoryStartDate, ContestName, ContestStartDate),
    FOREIGN KEY (TerritoryName, TerritoryStartDate) REFERENCES Territory (TerritoryName, StartDate),
    FOREIGN KEY (ContestName, ContestStartDate) REFERENCES Contest (ContestName, StartDate)
);

CREATE TABLE StateOpDiv_Contest (
    StateOperationDivisionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    DivStartDate CHAR(10) NOT NULL,
    ContestName CHAR(10) NOT NULL,
    ContestStartDate CHAR(10) NOT NULL,
    PRIMARY KEY (
        StateOperationDivisionName, TerritoryName, StateOperationName,
        StateCode, DivStartDate, ContestName, ContestStartDate
    ),
    FOREIGN KEY (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, DivStartDate)
        REFERENCES StateOperationDivision (StateOperationDivisionName, TerritoryName, StateOperationName, StateCode, StartDate),
    FOREIGN KEY (ContestName, ContestStartDate) REFERENCES Contest (ContestName, StartDate)
);

CREATE TABLE Regional_Contest (
    RegionName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    RegionStartDate CHAR(10) NOT NULL,
    ContestName CHAR(10) NOT NULL,
    ContestStartDate CHAR(10) NOT NULL,
    PRIMARY KEY (
        RegionName, TerritoryName, StateOperationName, StateOperationDivisionName,
        StateCode, RegionStartDate, ContestName, ContestStartDate
    ),
    FOREIGN KEY (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, RegionStartDate
    ) REFERENCES Region (
        RegionName, TerritoryName, StateOperationName,
        StateOperationDivisionName, StateCode, StartDate
    ),
    FOREIGN KEY (ContestName, ContestStartDate) REFERENCES Contest (ContestName, StartDate)
);

CREATE TABLE District_Contest (
    DistrictName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    DistrictStartDate CHAR(10) NOT NULL,
    ContestName CHAR(10) NOT NULL,
    ContestStartDate CHAR(10) NOT NULL,
    PRIMARY KEY (
        DistrictName, TerritoryName, StateOperationName, StateOperationDivisionName,
        RegionName, StateCode, DistrictStartDate, ContestName, ContestStartDate
    ),
    FOREIGN KEY (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, DistrictStartDate
    ) REFERENCES District (
        DistrictName, TerritoryName, StateOperationName,
        StateOperationDivisionName, RegionName, StateCode, StartDate
    ),
    FOREIGN KEY (ContestName, ContestStartDate) REFERENCES Contest (ContestName, StartDate)
);

CREATE TABLE Assoc_Contest (
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    ContestName CHAR(10) NOT NULL,
    ContestStartDate CHAR(10) NOT NULL,
    PRIMARY KEY (
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB,
        ContestName, ContestStartDate
    ),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB),
    FOREIGN KEY (ContestName, ContestStartDate) REFERENCES Contest (ContestName, StartDate)
);

CREATE TABLE Assoc_DBAs (
    DBAName CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    DBA_TIN CHAR(10),
    AssocPhone CHAR(10),
    ConsolAssocID CHAR(10),
    CorpEMailAddress CHAR(10),
    AssocAddress1 CHAR(10),
    AssocAddress2 CHAR(10),
    AssocCity CHAR(10),
    AssocState CHAR(10),
    AssocZip CHAR(10),
    Description CHAR(10),
    StartDate CHAR(10),
    PRIMARY KEY (DBAName, AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE WritingNumber (
    CompanyCode CHAR(10) NOT NULL,
    WritingNumber CHAR(10) NOT NULL,
    IssueDate CHAR(10),
    Status CHAR(10),
    VestedFlag CHAR(10),
    TerminationDate CHAR(10),
    ReinstatementDate CHAR(10),
    NoPayRateNumerator CHAR(10),
    NoPayRateDenominator CHAR(10),
    DBAName CHAR(10),
    AssocLastName CHAR(10),
    AssocFirstName CHAR(10),
    AssocMiddleInitial CHAR(10),
    AssocSuffix CHAR(10),
    AssocDOB CHAR(10),
    PRIMARY KEY (CompanyCode, WritingNumber),
    FOREIGN KEY (CompanyCode) REFERENCES CompanyCode (CompanyCode),
    FOREIGN KEY (DBAName, AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Assoc_DBAs (DBAName, AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE ManagerContract (
    SitCode CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    WritingNumber CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    IssueDate CHAR(10) NOT NULL,
    ContractType CHAR(10),
    ContractSignDate CHAR(10),
    ContractProcessDate CHAR(10),
    ParentSitCode CHAR(10),
    ParentCompanyCode CHAR(10),
    ParentWritingNumber CHAR(10),
    ParentLevel CHAR(10),
    ParentIssueDate CHAR(10),
    CommissionCode CHAR(10),
    Role CHAR(10),
    TerritoryName CHAR(10),
    StateOperationName CHAR(10),
    StateOperationDivisionName CHAR(10),
    StateCode CHAR(10),
    RegionName CHAR(10),
    DistrictName CHAR(10),
    StartDate CHAR(10),
    EndDate CHAR(10),
    AssocLastName CHAR(10),
    AssocFirstName CHAR(10),
    AssocMiddleInitial CHAR(10),
    AssocSuffix CHAR(10),
    AssocDOB CHAR(10),
    PRIMARY KEY (SitCode, CompanyCode, WritingNumber, Level, IssueDate),
    FOREIGN KEY (CompanyCode, WritingNumber) REFERENCES WritingNumber (CompanyCode, WritingNumber),
    FOREIGN KEY (Level) REFERENCES Level (Level),
    FOREIGN KEY (ParentSitCode, ParentCompanyCode, ParentWritingNumber, ParentLevel, ParentIssueDate)
        REFERENCES ManagerContract (SitCode, CompanyCode, WritingNumber, Level, IssueDate),
    FOREIGN KEY (Role) REFERENCES AssociateRole (Role),
    FOREIGN KEY (
        TerritoryName, StateOperationName, StateOperationDivisionName,
        RegionName, DistrictName, StateCode, StartDate
    ) REFERENCES CoordPositionProdChain (
        TerritoryName, StateOperationName, StateOperationDivisionName,
        RegionName, DistrictName, StateCode, StartDate
    ),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE Account_Associate (
    SitCode CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    WritingNumber CHAR(10) NOT NULL,
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    AcctCompanyCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    IssueDate CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    Role CHAR(10) NOT NULL,
    StopDate CHAR(10),
    PRIMARY KEY (
        SitCode, CompanyCode, WritingNumber,
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, AcctCompanyCode,
        Level, IssueDate, StartDate, Role
    ),
    FOREIGN KEY (SitCode, CompanyCode, WritingNumber, Level, IssueDate)
        REFERENCES ManagerContract (SitCode, CompanyCode, WritingNumber, Level, IssueDate),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, AcctCompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (Role) REFERENCES AssociateRole (Role)
);

CREATE TABLE AssociateService (
    Role CHAR(10) NOT NULL,
    SitCode CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    WritingNumber CHAR(10) NOT NULL,
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    AcctCompanyCode CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    IssueDate CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    LastServiceDate CHAR(10) NOT NULL,
    ServiceType CHAR(10),
    PRIMARY KEY (
        Role, SitCode, CompanyCode, WritingNumber,
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, AcctCompanyCode,
        Level, IssueDate, StartDate, LastServiceDate
    ),
    FOREIGN KEY (
        SitCode, CompanyCode, WritingNumber,
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, AcctCompanyCode,
        Level, IssueDate, StartDate, Role
    ) REFERENCES Account_Associate (
        SitCode, CompanyCode, WritingNumber,
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, AcctCompanyCode,
        Level, IssueDate, StartDate, Role
    ),
    FOREIGN KEY (Role) REFERENCES AssociateRole (Role)
);

CREATE TABLE PayAdvance (
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    AdvanceDate CHAR(10) NOT NULL,
    AdvanceAmount CHAR(10),
    PRIMARY KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB, AdvanceDate),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE AssocRelation (
    RelationType CHAR(10) NOT NULL,
    RelationTypeDate CHAR(10) NOT NULL,
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    RelLastName CHAR(10) NOT NULL,
    RelFirstName CHAR(10) NOT NULL,
    RelMiddleInitial CHAR(10) NOT NULL,
    RelSuffix CHAR(10) NOT NULL,
    RelDOB CHAR(10) NOT NULL,
    RelationTypeStopDate CHAR(10),
    PRIMARY KEY (
        RelationType, RelationTypeDate,
        AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB,
        RelLastName, RelFirstName, RelMiddleInitial, RelSuffix, RelDOB
    ),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB),
    FOREIGN KEY (RelLastName, RelFirstName, RelMiddleInitial, RelSuffix, RelDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE Material (
    MaterialName CHAR(10) NOT NULL,
    MaterialDescription CHAR(10),
    PRIMARY KEY (MaterialName)
);

CREATE TABLE AssocMaterial (
    AssocLastName CHAR(10) NOT NULL,
    AssocFirstName CHAR(10) NOT NULL,
    AssocMiddleInitial CHAR(10) NOT NULL,
    AssocSuffix CHAR(10) NOT NULL,
    AssocDOB CHAR(10) NOT NULL,
    MaterialName CHAR(10) NOT NULL,
    PRIMARY KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB, MaterialName),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB),
    FOREIGN KEY (MaterialName) REFERENCES Material (MaterialName)
);

CREATE TABLE License (
    LicenseState CHAR(10) NOT NULL,
    LicenseNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    IssueDate CHAR(10),
    ExpirationDate CHAR(10),
    PRIMARY KEY (LicenseState, LicenseNumber, LineOfBusiness),
    FOREIGN KEY (LineOfBusiness) REFERENCES Product_h (LineOfBusiness)
);

CREATE TABLE License_WritingNumber (
    LicenseState CHAR(10) NOT NULL,
    LicenseNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    WritingNumber CHAR(10) NOT NULL,
    PRIMARY KEY (LicenseState, LicenseNumber, LineOfBusiness, CompanyCode, WritingNumber),
    FOREIGN KEY (LicenseState, LicenseNumber, LineOfBusiness)
        REFERENCES License (LicenseState, LicenseNumber, LineOfBusiness),
    FOREIGN KEY (CompanyCode, WritingNumber)
        REFERENCES WritingNumber (CompanyCode, WritingNumber)
);

CREATE TABLE Prospect (
    ProspectName CHAR(10) NOT NULL,
    ProspectAddress1 CHAR(10) NOT NULL,
    ProspectAddress2 CHAR(10) NOT NULL,
    ProspectCity CHAR(10) NOT NULL,
    ProspectState CHAR(10) NOT NULL,
    ProspectZip CHAR(10) NOT NULL,
    AccountName CHAR(10),
    AccountName2 CHAR(10),
    LocationAddress1 CHAR(10),
    LocationAddress2 CHAR(10),
    LocationCity CHAR(10),
    LocationState CHAR(10),
    LocationZip CHAR(10),
    CompanyCode CHAR(10),
    ProspectPhone CHAR(10),
    ContactDate CHAR(10),
    AssocLastName CHAR(10),
    AssocFirstName CHAR(10),
    AssocMiddleInitial CHAR(10),
    AssocSuffix CHAR(10),
    AssocDOB CHAR(10),
    PRIMARY KEY (
        ProspectName, ProspectAddress1, ProspectAddress2,
        ProspectCity, ProspectState, ProspectZip
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
        REFERENCES Associate_h (AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix, AssocDOB)
);

CREATE TABLE ProspectItem (
    ProspectName CHAR(10) NOT NULL,
    ProspectAddress1 CHAR(10) NOT NULL,
    ProspectAddress2 CHAR(10) NOT NULL,
    ProspectCity CHAR(10) NOT NULL,
    ProspectState CHAR(10) NOT NULL,
    ProspectZip CHAR(10) NOT NULL,
    ItemDescription CHAR(10),
    PRIMARY KEY (
        ProspectName, ProspectAddress1, ProspectAddress2,
        ProspectCity, ProspectState, ProspectZip
    ),
    FOREIGN KEY (
        ProspectName, ProspectAddress1, ProspectAddress2,
        ProspectCity, ProspectState, ProspectZip
    ) REFERENCES Prospect (
        ProspectName, ProspectAddress1, ProspectAddress2,
        ProspectCity, ProspectState, ProspectZip
    )
);

CREATE TABLE Contract_h (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    ActivityStatus CHAR(10),
    ActivityStatusDate CHAR(10),
    CoverageType CHAR(10),
    BillingMethod CHAR(10),
    AccountName CHAR(10),
    AccountName2 CHAR(10),
    LocationAddress1 CHAR(10),
    LocationAddress2 CHAR(10),
    LocationCity CHAR(10),
    LocationState CHAR(10),
    LocationZip CHAR(10),
    CompanyCode CHAR(10),
    IndividualCompanyCode CHAR(10),
    SuspendCode CHAR(10),
    ExceptionCode CHAR(10),
    EffectiveDate CHAR(10),
    AutoPremiumLoan CHAR(10),
    CreditCardNo CHAR(10),
    ExpirationDate CHAR(10),
    CardType CHAR(10),
    BankingTransitNumber CHAR(10),
    BankingAccountType CHAR(10),
    BankingAccountNumber CHAR(10),
    PremiumPaymentLimit CHAR(10),
    SubstandardRate CHAR(10),
    ValuationInterestCode CHAR(10),
    SupplementalBenefitPlan CHAR(10),
    SpecialAssemblyCode CHAR(10),
    WholeLifeFlag CHAR(10),
    PayUpDate CHAR(10),
    Duration CHAR(10),
    Language CHAR(10),
    PMR_G_Fields CHAR(10),
    PMR_G3_Fields CHAR(10),
    PMR_GA_Fields CHAR(10),
    PMR_GB_Fields CHAR(10),
    PMR_GC_Fields CHAR(10),
    PMR_S_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (LineOfBusiness, SeriesName, PlanName)
        REFERENCES ProductPlan_h (LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ) REFERENCES Account_h (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip, CompanyCode
    ),
    FOREIGN KEY (IndividualCompanyCode) REFERENCES CompanyCode (CompanyCode)
);

CREATE TABLE LegacyPolicy_Account (
    AccountName CHAR(10) NOT NULL,
    AccountName2 CHAR(10) NOT NULL,
    LocationAddress1 CHAR(10) NOT NULL,
    LocationAddress2 CHAR(10) NOT NULL,
    LocationCity CHAR(10) NOT NULL,
    LocationState CHAR(10) NOT NULL,
    LocationZip CHAR(10) NOT NULL,
    AliasSource CHAR(10) NOT NULL,
    AliasID CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PRIMARY KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip,
        AliasSource, AliasID, CompanyCode,
        ContractNumber, LineOfBusiness, SeriesName, PlanName
    ),
    FOREIGN KEY (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip,
        AliasSource, AliasID, CompanyCode
    ) REFERENCES AccountLegacyAlias (
        AccountName, AccountName2, LocationAddress1, LocationAddress2,
        LocationCity, LocationState, LocationZip,
        AliasSource, AliasID, CompanyCode
    ),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE Contract_PayAdvance (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PMR_G1_Fields CHAR(10),
    PMR_G2_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE ContractUnderwriting (
    Underwriter CHAR(10) NOT NULL,
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PRIMARY KEY (Underwriter, ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE UnderWritingImage (
    Underwriter CHAR(10) NOT NULL,
    ContractNumber CHAR(10) NOT NULL,
    DocumentID CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    ImageFileLocation CHAR(10),
    Type CHAR(10),
    DateReceived CHAR(10),
    PRIMARY KEY (Underwriter, ContractNumber, DocumentID, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (Underwriter, ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES ContractUnderwriting (Underwriter, ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE FLEXAgreement (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    TransitCivFlag CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE AHPolicy (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE AHPolicyEvent (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PMR_M0_Fields CHAR(10),
    PMR_M1_Fields CHAR(10),
    PMR_M2_Fields CHAR(10),
    PMR_M3_Fields CHAR(10),
    PMR_M4_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES AHPolicy (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE LifePolicy (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    InvestmentCode CHAR(10),
    DeclaredSourceCode CHAR(10),
    InterestType CHAR(10),
    Principal CHAR(10),
    InterestRate CHAR(10),
    AccruedInterest CHAR(10),
    BillingCode CHAR(10),
    PaidToDate CHAR(10),
    LastActivityDate CHAR(10),
    LegalLastName CHAR(10),
    LegalFirstName CHAR(10),
    LegalMiddleInitial CHAR(10),
    LegalNameChangeReason CHAR(10),
    CashValue CHAR(10),
    Mortality CHAR(10),
    PMR_D_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE LifePolicyEvent (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PMR_M1_Fields CHAR(10),
    PMR_M4_Fields CHAR(10),
    PMR_M5_Fields CHAR(10),
    PMR_M6_Fields CHAR(10),
    PMR_M7_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES LifePolicy (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE ContractBenefit (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PolicyCountContribution CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ProductRider_h (LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE AHBenefit (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PMR_A_AH_Fields CHAR(10),
    PMR_X_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ContractBenefit (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE LifeBenefit (
    ContractNumber CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PMR_A_Life_Fields CHAR(10),
    PMR_R_Fields CHAR(10),
    PMR_V_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, SeriesName, LineOfBusiness, PlanName, RiderName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ContractBenefit (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE LifeFinancial (
    ContractNumber CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PMR_E_Life_Fields CHAR(10),
    PMR_F_Life_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, SeriesName, LineOfBusiness, PlanName, RiderName),
    FOREIGN KEY (ContractNumber, SeriesName, LineOfBusiness, PlanName, RiderName)
        REFERENCES LifeBenefit (ContractNumber, SeriesName, LineOfBusiness, PlanName, RiderName)
);

CREATE TABLE ContractPremium (
    PremiumCode CHAR(10) NOT NULL,
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    AppSignDate CHAR(10) NOT NULL,
    AnnualizedPremium CHAR(10),
    ProcessDate CHAR(10),
    PRIMARY KEY (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ContractBenefit (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
);

CREATE TABLE AHPremium (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PremiumCode CHAR(10) NOT NULL,
    AppSignDate CHAR(10) NOT NULL,
    PMR_P_AH_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, PremiumCode, AppSignDate),
    FOREIGN KEY (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate)
        REFERENCES ContractPremium (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate)
);

CREATE TABLE LifePremium (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PremiumCode CHAR(10) NOT NULL,
    AppSignDate CHAR(10) NOT NULL,
    PMR_A_Life_Fields CHAR(10),
    PMR_B_Life_Fields CHAR(10),
    PMR_P_Life_Fields CHAR(10),
    PMR_W_Fields CHAR(10),
    PRIMARY KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, PremiumCode, AppSignDate),
    FOREIGN KEY (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate)
        REFERENCES ContractPremium (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate)
);

CREATE TABLE Premium_MgmtContract (
    ContractNumber CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    SitCode CHAR(10) NOT NULL,
    WritingNumber CHAR(10) NOT NULL,
    Level CHAR(10) NOT NULL,
    CompanyCode CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PremiumCode CHAR(10) NOT NULL,
    AppSignDate CHAR(10) NOT NULL,
    IssueDate CHAR(10) NOT NULL,
    Amount CHAR(10),
    CommissionRate CHAR(10),
    PMR_C_Fields CHAR(10),
    PRIMARY KEY (
        ContractNumber, RiderName, SitCode, WritingNumber, Level,
        CompanyCode, LineOfBusiness, SeriesName, PlanName, PremiumCode, AppSignDate, IssueDate
    ),
    FOREIGN KEY (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate)
        REFERENCES ContractPremium (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate),
    FOREIGN KEY (SitCode, CompanyCode, WritingNumber, Level, IssueDate)
        REFERENCES ManagerContract (SitCode, CompanyCode, WritingNumber, Level, IssueDate)
);

CREATE TABLE CoordPosition_ProductionAsset (
    ContractNumber CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    TerritoryName CHAR(10) NOT NULL,
    StateOperationName CHAR(10) NOT NULL,
    StateOperationDivisionName CHAR(10) NOT NULL,
    DistrictName CHAR(10) NOT NULL,
    RegionName CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    StateCode CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PremiumCode CHAR(10) NOT NULL,
    AppSignDate CHAR(10) NOT NULL,
    StartDate CHAR(10) NOT NULL,
    ProductionCreditSplitPercentage CHAR(10),
    PRIMARY KEY (
        ContractNumber, RiderName, TerritoryName, StateOperationName,
        StateOperationDivisionName, DistrictName, RegionName,
        LineOfBusiness, SeriesName, StateCode, PlanName, PremiumCode, AppSignDate, StartDate
    ),
    FOREIGN KEY (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate)
        REFERENCES ContractPremium (PremiumCode, ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, AppSignDate),
    FOREIGN KEY (
        TerritoryName, StateOperationName, StateOperationDivisionName,
        RegionName, DistrictName, StateCode, StartDate
    ) REFERENCES CoordPositionProdChain (
        TerritoryName, StateOperationName, StateOperationDivisionName,
        RegionName, DistrictName, StateCode, StartDate
    )
);

CREATE TABLE ContractingPartyRole (
    Role CHAR(10) NOT NULL,
    Description CHAR(10),
    PRIMARY KEY (Role)
);

CREATE TABLE ContractingPartyInRole (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    Role CHAR(10) NOT NULL,
    PRIMARY KEY (
        ContractNumber, LineOfBusiness, SeriesName, PlanName,
        CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB,
        Role
    ),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB),
    FOREIGN KEY (Role) REFERENCES ContractingPartyRole (Role)
);

CREATE TABLE BenefitForBenefitingParty (
    ContractNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    CustLastName CHAR(10) NOT NULL,
    CustFirstName CHAR(10) NOT NULL,
    CustMiddleInitial CHAR(10) NOT NULL,
    CustSuffix CHAR(10) NOT NULL,
    CustDOB CHAR(10) NOT NULL,
    Role CHAR(10) NOT NULL,
    PRIMARY KEY (
        ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName,
        CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB,
        Role
    ),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ContractBenefit (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB),
    FOREIGN KEY (Role) REFERENCES ContractingPartyRole (Role)
);

CREATE TABLE FinancialInstitution (
    FIName CHAR(10) NOT NULL,
    FIAddress1 CHAR(10) NOT NULL,
    FINAddress2 CHAR(10) NOT NULL,
    FINCity CHAR(10) NOT NULL,
    FINState CHAR(10) NOT NULL,
    FINZip CHAR(10) NOT NULL,
    FIPhone CHAR(10) NOT NULL,
    PRIMARY KEY (FIName, FIAddress1, FINAddress2, FINCity, FINState, FINZip, FIPhone)
);

CREATE TABLE Invoice (
    InvoiceNumber CHAR(10) NOT NULL,
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    CustLastName CHAR(10),
    CustFirstName CHAR(10),
    CustMiddleInitial CHAR(10),
    CustSuffix CHAR(10),
    CustDOB CHAR(10),
    PaidDate CHAR(10),
    DueDate CHAR(10),
    RunDate CHAR(10),
    PRIMARY KEY (
        InvoiceNumber, BAcctName, BAcctName2, BillingAddress1,
        BillingAddress2, BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ) REFERENCES BillingAccount_h (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE InvoiceDetail (
    InvoiceNumber CHAR(10) NOT NULL,
    BAcctName CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    InvoiceLineNumber CHAR(10),
    ContractNumber CHAR(10),
    DetailID CHAR(10),
    ConversionPendingFlag CHAR(10),
    PaidAheadFlag CHAR(10),
    PremiumSubTotal CHAR(10),
    LineOfBusiness CHAR(10),
    SeriesName CHAR(10),
    PlanName CHAR(10),
    PRIMARY KEY (
        InvoiceNumber, BAcctName, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip, BAcctName2
    ),
    FOREIGN KEY (
        InvoiceNumber, BAcctName, BAcctName2, BillingAddress1,
        BillingAddress2, BillingCity, BillingState, BillingZip
    ) REFERENCES Invoice (
        InvoiceNumber, BAcctName, BAcctName2, BillingAddress1,
        BillingAddress2, BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE InvoiceDetailActivity (
    InvoiceNumber CHAR(10) NOT NULL,
    BAcctName CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    PRIMARY KEY (
        InvoiceNumber, BAcctName, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip, BAcctName2
    ),
    FOREIGN KEY (
        InvoiceNumber, BAcctName, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip, BAcctName2
    ) REFERENCES InvoiceDetail (
        InvoiceNumber, BAcctName, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip, BAcctName2
    )
);

CREATE TABLE InvoiceGrouping (
    InvoiceNumber CHAR(10) NOT NULL,
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    PRIMARY KEY (
        InvoiceNumber, BAcctName, BAcctName2, BillingAddress1,
        BillingAddress2, BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (
        InvoiceNumber, BAcctName, BAcctName2, BillingAddress1,
        BillingAddress2, BillingCity, BillingState, BillingZip
    ) REFERENCES Invoice (
        InvoiceNumber, BAcctName, BAcctName2, BillingAddress1,
        BillingAddress2, BillingCity, BillingState, BillingZip
    )
);

CREATE TABLE Remittance (
    ContractNumber CHAR(10) NOT NULL,
    FIName CHAR(10) NOT NULL,
    FIAddress1 CHAR(10) NOT NULL,
    FIPhone CHAR(10) NOT NULL,
    FINAddress2 CHAR(10) NOT NULL,
    FINCity CHAR(10) NOT NULL,
    FINState CHAR(10) NOT NULL,
    FINZip CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    CustFirstName CHAR(10),
    CustMiddleInitial CHAR(10),
    CustLastName CHAR(10),
    CustDOB CHAR(10),
    RemittanceFreq CHAR(10),
    RemittanceDate CHAR(10),
    PaymentMethod CHAR(10),
    PaymentDate CHAR(10),
    CustSuffix CHAR(10),
    PRIMARY KEY (
        ContractNumber, FIName, FIAddress1, FIPhone, FINAddress2,
        FINCity, FINState, FINZip, LineOfBusiness, SeriesName, PlanName
    ),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (FIName, FIAddress1, FINAddress2, FINCity, FINState, FINZip, FIPhone)
        REFERENCES FinancialInstitution (FIName, FIAddress1, FINAddress2, FINCity, FINState, FINZip, FIPhone),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE BillingAccount_Remittance (
    BAcctName CHAR(10) NOT NULL,
    BAcctName2 CHAR(10) NOT NULL,
    BillingAddress1 CHAR(10) NOT NULL,
    BillingAddress2 CHAR(10) NOT NULL,
    BillingCity CHAR(10) NOT NULL,
    BillingState CHAR(10) NOT NULL,
    BillingZip CHAR(10) NOT NULL,
    ContractNumber CHAR(10) NOT NULL,
    FIName CHAR(10) NOT NULL,
    FIAddress1 CHAR(10) NOT NULL,
    FIPhone CHAR(10) NOT NULL,
    FINAddress2 CHAR(10) NOT NULL,
    FINCity CHAR(10) NOT NULL,
    FINState CHAR(10) NOT NULL,
    FINZip CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    PRIMARY KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip,
        ContractNumber, FIName, FIAddress1, FIPhone, FINAddress2,
        FINCity, FINState, FINZip, LineOfBusiness, SeriesName, PlanName
    ),
    FOREIGN KEY (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ) REFERENCES BillingAccount_h (
        BAcctName, BAcctName2, BillingAddress1, BillingAddress2,
        BillingCity, BillingState, BillingZip
    ),
    FOREIGN KEY (
        ContractNumber, FIName, FIAddress1, FIPhone, FINAddress2,
        FINCity, FINState, FINZip, LineOfBusiness, SeriesName, PlanName
    ) REFERENCES Remittance (
        ContractNumber, FIName, FIAddress1, FIPhone, FINAddress2,
        FINCity, FINState, FINZip, LineOfBusiness, SeriesName, PlanName
    )
);

CREATE TABLE Claim (
    ClaimNumber CHAR(10) NOT NULL,
    ClaimDate CHAR(10),
    SettlementDate CHAR(10),
    WellnessEligibilityDate CHAR(10),
    PRIMARY KEY (ClaimNumber)
);

CREATE TABLE ClaimNote (
    ClaimNumber CHAR(10) NOT NULL,
    ContractNumber CHAR(10),
    LineOfBusiness CHAR(10),
    SeriesName CHAR(10),
    PlanName CHAR(10),
    PRIMARY KEY (ClaimNumber),
    FOREIGN KEY (ClaimNumber) REFERENCES Claim (ClaimNumber),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE ClaimImage (
    DocumentID CHAR(10) NOT NULL,
    ClaimNumber CHAR(10) NOT NULL,
    DocumentClass CHAR(10),
    ImageType CHAR(10),
    DateReceived CHAR(10),
    ProcessedDate CHAR(10),
    PRIMARY KEY (DocumentID, ClaimNumber),
    FOREIGN KEY (ClaimNumber) REFERENCES Claim (ClaimNumber)
);

CREATE TABLE Claimant_Participant (
    ContractNumber CHAR(10) NOT NULL,
    ClaimNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    CustLastName CHAR(10),
    CustFirstName CHAR(10),
    CustDOB CHAR(10),
    ParticipantLastName CHAR(10),
    ParticipantFirstName CHAR(10),
    ParticipantDOB CHAR(10),
    ParticipantMiddleInitial CHAR(10),
    CustMiddleInitial CHAR(10),
    ParticipantSuffix CHAR(10),
    CustSuffix CHAR(10),
    PRIMARY KEY (ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ClaimNumber) REFERENCES Claim (ClaimNumber),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Contract_h (ContractNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB),
    FOREIGN KEY (ParticipantLastName, ParticipantFirstName, ParticipantMiddleInitial, ParticipantSuffix, ParticipantDOB)
        REFERENCES Customer (CustLastName, CustFirstName, CustMiddleInitial, CustSuffix, CustDOB)
);

CREATE TABLE ClaimantImage (
    DocumentID CHAR(10) NOT NULL,
    ContractNumber CHAR(10) NOT NULL,
    ClaimNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    ImageFileLocation CHAR(10),
    DateReceived CHAR(10),
    DatePending CHAR(10),
    PRIMARY KEY (DocumentID, ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Claimant_Participant (ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName)
);

CREATE TABLE ClaimEvent (
    ClaimNumber CHAR(10) NOT NULL,
    FIName CHAR(10) NOT NULL,
    FIAddress1 CHAR(10) NOT NULL,
    FINAddress2 CHAR(10) NOT NULL,
    FINCity CHAR(10) NOT NULL,
    FINState CHAR(10) NOT NULL,
    FINZip CHAR(10) NOT NULL,
    FIPhone CHAR(10) NOT NULL,
    PRIMARY KEY (ClaimNumber, FIName, FIAddress1, FINAddress2, FINCity, FINState, FINZip, FIPhone),
    FOREIGN KEY (ClaimNumber) REFERENCES Claim (ClaimNumber),
    FOREIGN KEY (FIName, FIAddress1, FINAddress2, FINCity, FINState, FINZip, FIPhone)
        REFERENCES FinancialInstitution (FIName, FIAddress1, FINAddress2, FINCity, FINState, FINZip, FIPhone)
);

CREATE TABLE Coverage_Claim (
    ContractNumber CHAR(10) NOT NULL,
    ClaimNumber CHAR(10) NOT NULL,
    LineOfBusiness CHAR(10) NOT NULL,
    SeriesName CHAR(10) NOT NULL,
    PlanName CHAR(10) NOT NULL,
    RiderName CHAR(10) NOT NULL,
    PRIMARY KEY (ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName, RiderName),
    FOREIGN KEY (ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName)
        REFERENCES Claimant_Participant (ContractNumber, ClaimNumber, LineOfBusiness, SeriesName, PlanName),
    FOREIGN KEY (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
        REFERENCES ContractBenefit (ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName)
);