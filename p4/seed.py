from __future__ import annotations

import hashlib
import json
import os
from datetime import date

from sqlalchemy import create_engine, text
from sqlalchemy.engine import Connection

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg://postgres:password@localhost:5432/db",
)


def _sha256(seed_str: str) -> str:
    return hashlib.sha256(seed_str.encode("utf-8")).hexdigest()


def exec_statements(
    conn: Connection,
    statements: list[str],
    params: dict | None = None,
) -> None:
    for stmt in statements:
        conn.execute(text(stmt), params or {})


def get_or_create_address(
    conn: Connection,
    line1: str,
    zip_code: str,
    county_code: str,
    state_code: str,
    line2: str | None = None,
) -> int:
    row = conn.execute(
        text(
            """
            SELECT AddressID FROM Address
            WHERE AddressLine1 = :line1 AND ZipCode = :zip_code
            LIMIT 1
            """
        ),
        {"line1": line1, "zip_code": zip_code},
    ).fetchone()
    if row:
        return int(row[0])

    return int(
        conn.execute(
            text(
                """
                INSERT INTO Address (AddressLine1, AddressLine2, ZipCode, CountyCode, StateCode)
                VALUES (:line1, :line2, :zip_code, :county_code, :state_code)
                RETURNING AddressID
                """
            ),
            {
                "line1": line1,
                "line2": line2,
                "zip_code": zip_code,
                "county_code": county_code,
                "state_code": state_code,
            },
        ).scalar_one()
    )


def get_or_create_account(
    conn: Connection,
    name: str,
    address_id: int,
    company_code: str,
    tax_id: str,
    employees: int,
    status: str,
    group_no: str,
    industry: str,
) -> int:
    row = conn.execute(
        text("SELECT AccountID FROM Account_h WHERE AccountName = :name LIMIT 1"),
        {"name": name},
    ).fetchone()
    if row:
        return int(row[0])

    return int(
        conn.execute(
            text(
                """
                INSERT INTO Account_h (
                    AccountName, AccountName2, AddressID, CompanyCode, TaxIDNumber,
                    NumberOfEmployees, NumberOfEmployeesDate, ActivityStatus,
                    ActivityStatusDate, GroupNumber, AccountEstablishedDate,
                    IndustryDescription, DualCompanyFlag, ComplexAccountFlag
                )
                VALUES (
                    :name, '', :address_id, :company_code, :tax_id,
                    :employees, :today, :status,
                    :today, :group_no, DATE '2022-01-15',
                    :industry, FALSE, FALSE
                )
                RETURNING AccountID
                """
            ),
            {
                "name": name,
                "address_id": address_id,
                "company_code": company_code,
                "tax_id": tax_id,
                "employees": employees,
                "today": date(2026, 12, 1),
                "status": status,
                "group_no": group_no,
                "industry": industry,
            },
        ).scalar_one()
    )


def get_or_create_billing_account(
    conn: Connection,
    name: str,
    address_id: int,
    group_no: str,
    tax_id: str,
    geo_code: str,
) -> int:
    row = conn.execute(
        text("SELECT BillingAccountID FROM BillingAccount_h WHERE BAcctName = :name LIMIT 1"),
        {"name": name},
    ).fetchone()
    if row:
        return int(row[0])

    return int(
        conn.execute(
            text(
                """
                INSERT INTO BillingAccount_h (
                    BAcctName, BAcctName2, BillingAddressID, GroupNumber,
                    TaxIDNumber, GeoCode, OnlineBillingFlag
                )
                VALUES (:name, '', :address_id, :group_no, :tax_id, :geo_code, TRUE)
                RETURNING BillingAccountID
                """
            ),
            {
                "name": name,
                "address_id": address_id,
                "group_no": group_no,
                "tax_id": tax_id,
                "geo_code": geo_code,
            },
        ).scalar_one()
    )


def get_or_create_associate(
    conn: Connection,
    first: str,
    last: str,
    mid: str,
    dob: date,
    tenure: date,
) -> int:
    row = conn.execute(
        text(
            """
            SELECT AssociateID FROM Associate_h
            WHERE AssocLastName = :last AND AssocFirstName = :first AND AssocDOB = :dob
            LIMIT 1
            """
        ),
        {"last": last, "first": first, "dob": dob},
    ).fetchone()
    if row:
        return int(row[0])

    return int(
        conn.execute(
            text(
                """
                INSERT INTO Associate_h (
                    AssocLastName, AssocFirstName, AssocMiddleInitial, AssocSuffix,
                    AssocDOB, TenureDate
                )
                VALUES (:last, :first, :mid, '', :dob, :tenure)
                RETURNING AssociateID
                """
            ),
            {"last": last, "first": first, "mid": mid, "dob": dob, "tenure": tenure},
        ).scalar_one()
    )


def get_or_create_customer(
    conn: Connection,
    first: str,
    last: str,
    mid: str,
    dob: date,
    email: str,
    gender: str,
    ssn: str,
    ext_attrs: dict,
) -> int:
    row = conn.execute(
        text("SELECT CustomerID FROM Customer WHERE SSN_TIN = :ssn LIMIT 1"),
        {"ssn": ssn},
    ).fetchone()
    if row:
        return int(row[0])

    return int(
        conn.execute(
            text(
                """
                INSERT INTO Customer (
                    CustLastName, CustFirstName, CustMiddleInitial, CustSuffix,
                    CustDOB, CusteMailAddress, Gender, SSN_TIN, SSNType,
                    PreferredLanguage, StartDate, CustomerExtendedAttributes
                )
                VALUES (
                    :last, :first, :mid, '',
                    :dob, :email, :gender, :ssn, 'SSN',
                    'English', DATE '2025-01-10', CAST(:ext_json AS JSONB)
                )
                RETURNING CustomerID
                """
            ),
            {
                "last": last,
                "first": first,
                "mid": mid,
                "dob": dob,
                "email": email,
                "gender": gender,
                "ssn": ssn,
                "ext_json": json.dumps(ext_attrs),
            },
        ).scalar_one()
    )


def seed_all() -> None:
    engine = create_engine(DATABASE_URL)

    with engine.begin() as conn:
        exec_statements(
            conn,
            [
                """
                INSERT INTO CompanyCode (CompanyCode, CompanyName, LegacyCompanyNo)
                VALUES
                    ('ACME', 'Acme Mutual Insurance Corp', 'LEG-01'),
                    ('VANG', 'Vanguard Benefits Underwriters', 'LEG-02')
                ON CONFLICT (CompanyCode) DO NOTHING
                """,
                """
                INSERT INTO GeoCode (GeoCode, GeoDescription)
                VALUES
                    ('NE', 'Northeast Region'),
                    ('SE', 'Southeast Region'),
                    ('NW', 'Northwest Region'),
                    ('SW', 'Southwest Region')
                ON CONFLICT (GeoCode) DO NOTHING
                """,
                """
                INSERT INTO Level (Level, LevelName, LevelAbbreviation)
                VALUES
                    ('ASSOC', 'Writing Associate', 'ASC'),
                    ('DSC', 'District Sales Coordinator', 'DSC')
                ON CONFLICT (Level) DO NOTHING
                """,
                """
                INSERT INTO AssociateRole (Role, Description)
                VALUES
                    ('WRITING_AGENT', 'Primary writing associate on policy'),
                    ('ACCOUNT_MGR', 'Employer account relationship manager')
                ON CONFLICT (Role) DO NOTHING
                """,
                """
                INSERT INTO ContractingPartyRole (Role, Description)
                VALUES
                    ('INSURED', 'Primary insured individual'),
                    ('OWNER', 'Policy owner'),
                    ('BENEFICIARY', 'Designated beneficiary')
                ON CONFLICT (Role) DO NOTHING
                """,
                """
                INSERT INTO State (StateCode, StateName)
                VALUES
                    ('NY', 'New York'),
                    ('NJ', 'New Jersey'),
                    ('FL', 'Florida'),
                    ('WA', 'Washington'),
                    ('TX', 'Texas')
                ON CONFLICT (StateCode) DO NOTHING
                """,
                """
                INSERT INTO County (CountyCode, StateCode, CountyName)
                VALUES
                    ('36061', 'NY', 'New York County'),
                    ('34017', 'NJ', 'Hudson County'),
                    ('12086', 'FL', 'Miami-Dade County'),
                    ('53033', 'WA', 'King County'),
                    ('48201', 'TX', 'Harris County')
                ON CONFLICT (CountyCode, StateCode) DO NOTHING
                """,
                """
                INSERT INTO CountyZipCode (ZipCode, CountyCode, StateCode, CityName)
                VALUES
                    ('10003', '36061', 'NY', 'New York'),
                    ('07302', '34017', 'NJ', 'Jersey City'),
                    ('33131', '12086', 'FL', 'Miami'),
                    ('98101', '53033', 'WA', 'Seattle'),
                    ('77002', '48201', 'TX', 'Houston')
                ON CONFLICT (ZipCode, CountyCode, StateCode) DO NOTHING
                """,
            ],
        )

        addr_ny = get_or_create_address(conn, "251 Mercer St", "10003", "36061", "NY")
        addr_nj = get_or_create_address(conn, "100 Hudson St", "07302", "34017", "NJ")
        addr_fl = get_or_create_address(conn, "801 Brickell Ave", "33131", "12086", "FL")
        addr_wa = get_or_create_address(conn, "400 Pine St", "98101", "53033", "WA")
        addr_tx = get_or_create_address(conn, "1200 Smith St", "77002", "48201", "TX")

        agencies = [
            ("NY-DFS", "NY Dept of Financial Services", addr_ny),
            ("NJ-DOBI", "NJ Dept of Banking and Insurance", addr_nj),
            ("FL-OIR", "FL Office of Insurance Regulation", addr_fl),
            ("WA-OIC", "WA Office of the Insurance Commissioner", addr_wa),
            ("TX-TDI", "TX Department of Insurance", addr_tx),
        ]
        for agency_id, agency_name, aid in agencies:
            conn.execute(
                text(
                    """
                    INSERT INTO GovernmentAgency (AgencyID, AgencyName, AddressID)
                    VALUES (:id, :name, :aid)
                    ON CONFLICT (AgencyID) DO NOTHING
                    """
                ),
                {"id": agency_id, "name": agency_name, "aid": aid},
            )

        exec_statements(
            conn,
            [
                """
                INSERT INTO Product_h (LineOfBusiness, Description)
                VALUES
                    ('AH', 'Accident and Health Supplemental & Major Medical'),
                    ('LIFE', 'Term and Whole Life Insurance')
                ON CONFLICT (LineOfBusiness) DO NOTHING
                """,
                """
                INSERT INTO ProductSeries_h (LineOfBusiness, SeriesName, Description)
                VALUES
                    ('AH', 'HealthShield-2026', '2026 Employer Group A&H Series'),
                    ('LIFE', 'LifeGuard-2026', '2026 Individual & Group Life Series')
                ON CONFLICT (LineOfBusiness, SeriesName) DO NOTHING
                """,
                """
                INSERT INTO RateTier (SeriesName, LineOfBusiness, RateTierCode, TierMultiplier)
                VALUES
                    ('HealthShield-2026', 'AH', 'PREFERRED', 0.850),
                    ('HealthShield-2026', 'AH', 'STANDARD', 1.000),
                    ('HealthShield-2026', 'AH', 'SUBSTANDARD_A', 1.250),
                    ('HealthShield-2026', 'AH', 'SUBSTANDARD_B', 1.500),
                    ('LifeGuard-2026', 'LIFE', 'PREFERRED', 0.850),
                    ('LifeGuard-2026', 'LIFE', 'STANDARD', 1.000),
                    ('LifeGuard-2026', 'LIFE', 'SUBSTANDARD_A', 1.300),
                    ('LifeGuard-2026', 'LIFE', 'SUBSTANDARD_B', 1.600)
                ON CONFLICT (SeriesName, LineOfBusiness, RateTierCode) DO NOTHING
                """,
                """
                INSERT INTO ProductPlan_h (
                    LineOfBusiness, SeriesName, PlanName, RatebookLocationCode,
                    PlanCode, Description, Benefit, AnnualizedPremium
                )
                VALUES
                    ('AH', 'HealthShield-2026', 'Bronze Essential', 'RB-NAT-26', 'HS-BRZ',
                     'Core hospitalization and emergency medical protection', 'Hospital Indemnity', 3600.00),
                    ('AH', 'HealthShield-2026', 'Silver Plus', 'RB-NAT-26', 'HS-SLV',
                     'Balanced inpatient, outpatient, and preventive coverage', 'Comprehensive A&H', 5400.00),
                    ('AH', 'HealthShield-2026', 'Gold Premier', 'RB-NE-26', 'HS-GLD',
                     'Low-deductible executive medical and wellness plan', 'Premier A&H', 7800.00),
                    ('LIFE', 'LifeGuard-2026', 'Term 20 Level', 'RB-NAT-26', 'LG-T20',
                     '20-year level term life policy with $500k face amount', '$500k Death Benefit', 1200.00),
                    ('LIFE', 'LifeGuard-2026', 'Whole Life Core', 'RB-NAT-26', 'LG-WL1',
                     'Permanent whole life with cash value accumulation', '$250k Whole Life', 2800.00)
                ON CONFLICT (LineOfBusiness, SeriesName, PlanName) DO NOTHING
                """,
            ],
        )

        filings = [
            ("AH", "HealthShield-2026", "Bronze Essential", ["NY-DFS", "NJ-DOBI", "FL-OIR", "WA-OIC", "TX-TDI"]),
            ("AH", "HealthShield-2026", "Silver Plus", ["NY-DFS", "NJ-DOBI", "FL-OIR", "WA-OIC", "TX-TDI"]),
            ("AH", "HealthShield-2026", "Gold Premier", ["NY-DFS", "NJ-DOBI", "FL-OIR", "WA-OIC"]),
            ("LIFE", "LifeGuard-2026", "Term 20 Level", ["NY-DFS", "NJ-DOBI", "FL-OIR", "WA-OIC", "TX-TDI"]),
            ("LIFE", "LifeGuard-2026", "Whole Life Core", ["NY-DFS", "NJ-DOBI", "FL-OIR", "WA-OIC", "TX-TDI"]),
        ]
        for lob, series, plan, agency_ids in filings:
            for ag_id in agency_ids:
                conn.execute(
                    text(
                        """
                        INSERT INTO ProductPlan_GovernmentAgency (
                            LineOfBusiness, SeriesName, PlanName, AgencyID, FilingApprovalDate
                        )
                        VALUES (:lob, :series, :plan, :ag_id, DATE '2025-11-01')
                        ON CONFLICT (LineOfBusiness, SeriesName, PlanName, AgencyID) DO NOTHING
                        """
                    ),
                    {"lob": lob, "series": series, "plan": plan, "ag_id": ag_id},
                )

        riders = [
            ("AH", "HealthShield-2026", "Bronze Essential", "Base Plan Benefit", "Included core plan benefit", 0.00),
            ("AH", "HealthShield-2026", "Bronze Essential", "Accident Indemnity", "Lump-sum accidental injury payout", 420.00),
            ("AH", "HealthShield-2026", "Bronze Essential", "Dental & Vision", "Routine dental and optical care", 540.00),
            ("AH", "HealthShield-2026", "Silver Plus", "Base Plan Benefit", "Included core plan benefit", 0.00),
            ("AH", "HealthShield-2026", "Silver Plus", "Critical Illness", "$50k lump sum for major diagnosis", 780.00),
            ("AH", "HealthShield-2026", "Silver Plus", "Dental & Vision", "Routine dental and optical care", 540.00),
            ("AH", "HealthShield-2026", "Gold Premier", "Base Plan Benefit", "Included core plan benefit", 0.00),
            ("AH", "HealthShield-2026", "Gold Premier", "Critical Illness", "$75k lump sum for major diagnosis", 960.00),
            ("AH", "HealthShield-2026", "Gold Premier", "Executive Wellness", "Annual full diagnostic panel", 600.00),
            ("LIFE", "LifeGuard-2026", "Term 20 Level", "Base Plan Benefit", "Included core death benefit", 0.00),
            ("LIFE", "LifeGuard-2026", "Term 20 Level", "Accidental Death", "Double indemnity AD&D rider", 240.00),
            ("LIFE", "LifeGuard-2026", "Term 20 Level", "Waiver of Premium", "Waives premium during disability", 180.00),
            ("LIFE", "LifeGuard-2026", "Whole Life Core", "Base Plan Benefit", "Included core whole life benefit", 0.00),
            ("LIFE", "LifeGuard-2026", "Whole Life Core", "Paid-Up Additions", "Accelerated cash-value rider", 480.00),
        ]
        for lob, series, plan, rname, desc, prem in riders:
            conn.execute(
                text(
                    """
                    INSERT INTO ProductRider_h (
                        LineOfBusiness, SeriesName, PlanName, RiderName,
                        RateBookLocationCode, Description, AnnualizedPremium
                    )
                    VALUES (:lob, :series, :plan, :rname, 'RB-NAT-26', :desc, :prem)
                    ON CONFLICT (LineOfBusiness, SeriesName, PlanName, RiderName) DO NOTHING
                    """
                ),
                {"lob": lob, "series": series, "plan": plan, "rname": rname, "desc": desc, "prem": prem},
            )

        acct_hudson = get_or_create_account(
            conn, "Hudson Tech Partners", addr_nj, "ACME", "12-3456789", 240, "ACTIVE", "GRP-1001", "Software Engineering"
        )
        acct_metro = get_or_create_account(
            conn, "Metro Logistics LLC", addr_ny, "ACME", "23-4567890", 510, "ACTIVE", "GRP-1002", "Supply Chain & Freight"
        )
        acct_inactive = get_or_create_account(
            conn, "Legacy Retail Holdings", addr_tx, "VANG", "34-5678901", 85, "SUSPENDED", "GRP-9999", "Brick-and-Mortar Retail"
        )

        for aid, code in [(acct_hudson, "ELIGIBLE_GROUP"), (acct_metro, "ELIGIBLE_GROUP"), (acct_inactive, "INELIGIBLE_HOLD")]:
            conn.execute(
                text(
                    """
                    INSERT INTO AccountEligibility (AccountID, EligibilityCode, EffectiveDate)
                    VALUES (:aid, :code, DATE '2026-01-01')
                    ON CONFLICT (AccountID, EligibilityCode) DO NOTHING
                    """
                ),
                {"aid": aid, "code": code},
            )

        bacct_hudson = get_or_create_billing_account(conn, "Hudson Tech Billing", addr_nj, "GRP-1001", "12-3456789", "NE")
        bacct_metro = get_or_create_billing_account(conn, "Metro Logistics Billing", addr_ny, "GRP-1002", "23-4567890", "NE")

        for aid, bid in [(acct_hudson, bacct_hudson), (acct_metro, bacct_metro)]:
            for lob in ("AH", "LIFE"):
                conn.execute(
                    text(
                        """
                        INSERT INTO Account_BillingAccount (
                            AccountID, BillingAccountID, RelationshipType, StartDate,
                            LineOfBusiness, AccountType, BillingFrequency
                        )
                        VALUES (:aid, :bid, 'PRIMARY', DATE '2026-01-01', :lob, 'GROUP', 'MONTHLY')
                        ON CONFLICT DO NOTHING
                        """
                    ),
                    {"aid": aid, "bid": bid, "lob": lob},
                )
            for lob, series, plan, _ in filings:
                conn.execute(
                    text(
                        """
                        INSERT INTO Account_Product (AccountID, LineOfBusiness, SeriesName, PlanName)
                        VALUES (:aid, :lob, :series, :plan)
                        ON CONFLICT DO NOTHING
                        """
                    ),
                    {"aid": aid, "lob": lob, "series": series, "plan": plan},
                )

        assoc_1 = get_or_create_associate(conn, "Elena", "Rostova", "M", date(1988, 4, 12), date(2019, 6, 1))
        assoc_2 = get_or_create_associate(conn, "Marcus", "Vance", "J", date(1984, 9, 23), date(2017, 2, 15))

        def ensure_manager_contract(assoc_id: int, dba_name: str, wn: str, sit_code: str, addr_id: int) -> int:
            dba_row = conn.execute(
                text("SELECT AssocDBAID FROM Assoc_DBAs WHERE DBAName = :dba AND AssociateID = :aid"),
                {"dba": dba_name, "aid": assoc_id},
            ).fetchone()
            if dba_row:
                dba_id = int(dba_row[0])
            else:
                dba_id = int(
                    conn.execute(
                        text(
                            """
                            INSERT INTO Assoc_DBAs (DBAName, AssociateID, AssocPhone, CorpEMailAddress, AddressID, StartDate)
                            VALUES (:dba, :aid, '201-555-0199', :email, :addr_id, DATE '2020-01-01')
                            RETURNING AssocDBAID
                            """
                        ),
                        {
                            "dba": dba_name,
                            "aid": assoc_id,
                            "email": f"{wn.lower()}@acme-insurance.example",
                            "addr_id": addr_id,
                        },
                    ).scalar_one()
                )

            conn.execute(
                text(
                    """
                    INSERT INTO WritingNumber (CompanyCode, WritingNumber, AssocDBAID, IssueDate, Status, VestedFlag)
                    VALUES ('ACME', :wn, :dba_id, DATE '2020-01-01', 'ACTIVE', TRUE)
                    ON CONFLICT (CompanyCode, WritingNumber) DO NOTHING
                    """
                ),
                {"wn": wn, "dba_id": dba_id},
            )

            mc_row = conn.execute(
                text("SELECT ManagerContractID FROM ManagerContract WHERE WritingNumber = :wn AND SitCode = :sit"),
                {"wn": wn, "sit": sit_code},
            ).fetchone()
            if mc_row:
                return int(mc_row[0])

            return int(
                conn.execute(
                    text(
                        """
                        INSERT INTO ManagerContract (
                            SitCode, CompanyCode, WritingNumber, Level, IssueDate,
                            ContractType, ContractSignDate, CommissionCode, Role
                        )
                        VALUES (
                            :sit, 'ACME', :wn, 'ASSOC', DATE '2020-01-01',
                            'DIRECT', DATE '2020-01-01', 'COMM-STD-10', 'WRITING_AGENT'
                        )
                        RETURNING ManagerContractID
                        """
                    ),
                    {"sit": sit_code, "wn": wn},
                ).scalar_one()
            )

        mc_elena = ensure_manager_contract(assoc_1, "Rostova Benefits Agency", "WN-1001", "SIT-01", addr_nj)
        mc_marcus = ensure_manager_contract(assoc_2, "Vance Advisory Group", "WN-1002", "SIT-02", addr_ny)

        fi_row = conn.execute(
            text("SELECT FinancialInstitutionID FROM FinancialInstitution WHERE FIName = 'First Atlantic Bank'")
        ).fetchone()
        if fi_row:
            fi_id = int(fi_row[0])
        else:
            fi_id = int(
                conn.execute(
                    text(
                        """
                        INSERT INTO FinancialInstitution (FIName, AddressID, FIPhone, RoutingTransitNumber)
                        VALUES ('First Atlantic Bank', :addr_id, '800-555-0100', '021000021')
                        RETURNING FinancialInstitutionID
                        """
                    ),
                    {"addr_id": addr_ny},
                ).scalar_one()
            )

        customer_specs = [
            (
                "Claire", "Bennett", "A", date(1991, 5, 14), "claire.bennett@example.com", "F", "111-11-1001",
                addr_nj, acct_hudson, {"bmi": 24.2, "children": 1, "smoker": "no", "region": "northeast"},
            ),
            (
                "David", "Kowalski", "R", date(1979, 11, 2), "david.kowalski@example.com", "M", "111-11-1002",
                addr_ny, acct_metro, {"bmi": 33.8, "children": 2, "smoker": "yes", "region": "northeast"},
            ),
            (
                "Sofia", "Ramirez", "L", date(1986, 8, 19), "sofia.ramirez@example.com", "F", "111-11-1003",
                addr_fl, acct_hudson, {"bmi": 27.5, "children": 0, "smoker": "no", "region": "southeast"},
            ),
            (
                "Liam", "OConnor", "T", date(1972, 2, 28), "liam.oconnor@example.com", "M", "111-11-1004",
                addr_wa, acct_metro, {"bmi": 31.1, "children": 3, "smoker": "yes", "region": "northwest"},
            ),
            (
                "Priya", "Patel", "K", date(1995, 10, 7), "priya.patel@example.com", "F", "111-11-1005",
                addr_tx, acct_hudson, {"bmi": 22.9, "children": 0, "smoker": "no", "region": "southwest"},
            ),
        ]

        cust_ids: dict[str, int] = {}
        pi_ids: dict[str, int] = {}

        for first, last, mid, dob, email, gender, ssn, aid_addr, acct_id, ext in customer_specs:
            cid = get_or_create_customer(conn, first, last, mid, dob, email, gender, ssn, ext)
            cust_ids[first] = cid

            conn.execute(
                text(
                    """
                    INSERT INTO CustomerAddress (CustomerID, AddressID, AnnualStartDate, AddressTypeCode, SeasonalResidencyFlag)
                    VALUES (:cid, :aid, DATE '2025-01-01', 'PRIMARY', FALSE)
                    ON CONFLICT DO NOTHING
                    """
                ),
                {"cid": cid, "aid": aid_addr},
            )
            conn.execute(
                text(
                    """
                    INSERT INTO Account_Member (AccountID, CustomerID, StartDate, CustBAcctDepartment)
                    VALUES (:acct_id, :cid, DATE '2025-01-01', 'ENGINEERING')
                    ON CONFLICT DO NOTHING
                    """
                ),
                {"acct_id": acct_id, "cid": cid},
            )

            pi_row = conn.execute(
                text("SELECT PaymentInstrumentID FROM PaymentInstrument WHERE CustomerID = :cid LIMIT 1"),
                {"cid": cid},
            ).fetchone()
            if pi_row:
                pi_ids[first] = int(pi_row[0])
            else:
                pi_ids[first] = int(
                    conn.execute(
                        text(
                            """
                            INSERT INTO PaymentInstrument (
                                CustomerID, FinancialInstitutionID, PaymentMethodType,
                                CardType, CreditCardNoMasked, CardExpirationDate, ActiveFlag
                            )
                            VALUES (:cid, :fi_id, 'CREDIT_CARD', 'VISA', :masked, DATE '2029-12-31', TRUE)
                            RETURNING PaymentInstrumentID
                            """
                        ),
                        {"cid": cid, "fi_id": fi_id, "masked": f"****-****-****-{ssn[-4:]}"},
                    ).scalar_one()
                )

        docs = [
            (
                "DOC-2026-001", "UNDERWRITING", "MEDICAL_QUESTIONNAIRE", "application/json",
                "insurance-raw-zone", "raw/intake_david_kowalski.json",
                "s3://insurance-raw-zone/raw/intake_david_kowalski.json",
                1420, {"applicant": "David Kowalski", "smoker": "yes", "bmi": 33.8, "risk_flag": "high"},
                "David Kowalski medical questionnaire smoker elevated BMI northeast",
            ),
            (
                "DOC-2026-002", "UNDERWRITING", "MEDICAL_QUESTIONNAIRE", "text/plain",
                "insurance-raw-zone", "raw/intake_liam_oconnor.txt",
                "s3://insurance-raw-zone/raw/intake_liam_oconnor.txt",
                980, {"applicant": "Liam OConnor", "smoker": "yes", "bmi": 31.1, "risk_flag": "high"},
                "Liam OConnor medical intake smoker BMI northwest three dependents",
            ),
        ]
        for doc_id, dclass, dtype, mime, bucket, key, uri, size, meta, text_body in docs:
            conn.execute(
                text(
                    """
                    INSERT INTO DocumentArtifact (
                        DocumentID, DocumentClass, DocumentType, MimeType,
                        S3BucketName, S3ObjectKey, StorageURI, FileSizeBytes,
                        FileHashSHA256, DateReceived, ProcessedDate,
                        ExtractedMetadata, SearchVector
                    )
                    VALUES (
                        :doc_id, :dclass, :dtype, :mime,
                        :bucket, :key, :uri, :size,
                        :sha, DATE '2026-12-10', DATE '2026-12-10',
                        CAST(:meta AS JSONB), to_tsvector('english', :txt)
                    )
                    ON CONFLICT (DocumentID) DO NOTHING
                    """
                ),
                {
                    "doc_id": doc_id, "dclass": dclass, "dtype": dtype, "mime": mime,
                    "bucket": bucket, "key": key, "uri": uri, "size": size,
                    "sha": _sha256(uri), "meta": json.dumps(meta), "txt": text_body,
                },
            )

        contracts = [
            (
                "POL-2026-1001", "AH", "HealthShield-2026", "Silver Plus", acct_hudson,
                pi_ids["Claire"], "ACTIVE", 1.000, "NJ",
                {"predicted_charges": 6840.50, "risk_tier": "Standard", "model_version": 1},
            ),
            (
                "POL-2026-1002", "AH", "HealthShield-2026", "Gold Premier", acct_hudson,
                pi_ids["Sofia"], "ACTIVE", 1.000, "FL",
                {"predicted_charges": 8120.00, "risk_tier": "Standard", "model_version": 1},
            ),
            (
                "POL-2026-1003", "LIFE", "LifeGuard-2026", "Term 20 Level", acct_hudson,
                pi_ids["Priya"], "ACTIVE", 1.000, "TX",
                {"predicted_charges": 4150.25, "risk_tier": "Standard", "model_version": 1},
            ),
            (
                "POL-2026-2001", "AH", "HealthShield-2026", "Silver Plus", acct_metro,
                pi_ids["David"], "PENDING_UW", 1.000, "NY",
                {"predicted_charges": 39850.00, "risk_tier": "High Risk (Substandard)", "suggested_substandard_rate": 1.50, "model_version": 1},
            ),
            (
                "POL-2026-2002", "AH", "HealthShield-2026", "Bronze Essential", acct_metro,
                pi_ids["Liam"], "PENDING_UW", 1.000, "WA",
                {"predicted_charges": 36210.00, "risk_tier": "High Risk (Substandard)", "suggested_substandard_rate": 1.50, "model_version": 1},
            ),
        ]
        for cnum, lob, series, plan, acct_id, pi_id, status, sub_rate, state, ext_json in contracts:
            conn.execute(
                text(
                    """
                    INSERT INTO Contract_h (
                        ContractNumber, LineOfBusiness, SeriesName, PlanName,
                        AccountID, IndividualCompanyCode, DefaultPaymentInstrumentID,
                        ActivityStatus, ActivityStatusDate, CoverageType, BillingMethod,
                        EffectiveDate, SubstandardRate, StatutoryStateCode,
                        PolicyMasterExtendedJSON
                    )
                    VALUES (
                        :cnum, :lob, :series, :plan,
                        :acct_id, 'ACME', :pi_id,
                        :status, DATE '2026-12-10', 'INDIVIDUAL', 'DIRECT_BILL',
                        DATE '2026-01-15', :sub_rate, :state,
                        CAST(:ext AS JSONB)
                    )
                    ON CONFLICT (ContractNumber) DO NOTHING
                    """
                ),
                {
                    "cnum": cnum, "lob": lob, "series": series, "plan": plan,
                    "acct_id": acct_id, "pi_id": pi_id, "status": status,
                    "sub_rate": sub_rate, "state": state, "ext": json.dumps(ext_json),
                },
            )

        for cnum, cname in [
            ("POL-2026-1001", "Claire"),
            ("POL-2026-1002", "Sofia"),
            ("POL-2026-1003", "Priya"),
            ("POL-2026-2001", "David"),
            ("POL-2026-2002", "Liam"),
        ]:
            conn.execute(
                text(
                    """
                    INSERT INTO ContractingPartyInRole (ContractNumber, CustomerID, Role, EffectiveDate)
                    VALUES (:cnum, :cid, 'INSURED', DATE '2026-01-15')
                    ON CONFLICT DO NOTHING
                    """
                ),
                {"cnum": cnum, "cid": cust_ids[cname]},
            )

        for cnum, uw, doc_id in [
            ("POL-2026-2001", "UW-JSMITH", "DOC-2026-001"),
            ("POL-2026-2002", "UW-JSMITH", "DOC-2026-002"),
        ]:
            exec_statements(
                conn,
                [
                    """
                    INSERT INTO ContractUnderwriting (Underwriter, ContractNumber, DecisionCode, DecisionDate)
                    VALUES (:uw, :cnum, 'PENDING', DATE '2026-12-10')
                    ON CONFLICT DO NOTHING
                    """,
                    """
                    INSERT INTO UnderWritingImage (Underwriter, ContractNumber, DocumentID, ReviewStatus)
                    VALUES (:uw, :cnum, :doc_id, 'PENDING_REVIEW')
                    ON CONFLICT DO NOTHING
                    """,
                ],
                {"uw": uw, "cnum": cnum, "doc_id": doc_id},
            )

        exec_statements(
            conn,
            [
                """
                INSERT INTO AHPolicy (ContractNumber, EliminationPeriodDays, BenefitPeriodMonths)
                VALUES
                    ('POL-2026-1001', 30, 24),
                    ('POL-2026-1002', 14, 36)
                ON CONFLICT DO NOTHING
                """,
                """
                INSERT INTO AHPolicyEvent (
                    ContractNumber, EventSequenceNo, EventTypeCode, EventEffectiveDate, EventAmount, EventAttributesJSON
                )
                VALUES
                    ('POL-2026-1001', 1, 'POLICY_BOUND', DATE '2026-01-15', 5940.00, CAST('{"channel": "web_portal"}' AS JSONB)),
                    ('POL-2026-1002', 1, 'POLICY_BOUND', DATE '2026-02-01', 8760.00, CAST('{"channel": "agent_portal"}' AS JSONB))
                ON CONFLICT DO NOTHING
                """,
                """
                INSERT INTO LifePolicy (
                    ContractNumber, Principal, InterestRate, BillingCode,
                    PaidToDate, LastActivityDate, LegalLastName, LegalFirstName, CashValue
                )
                VALUES (
                    'POL-2026-1003', 500000.00, 0.000, 'MONTHLY',
                    DATE '2026-12-01', DATE '2026-12-01', 'Patel', 'Priya', 0.00
                )
                ON CONFLICT DO NOTHING
                """,
                """
                INSERT INTO LifePolicyEvent (
                    ContractNumber, EventSequenceNo, EventTypeCode, EventEffectiveDate, EventAmount, EventAttributesJSON
                )
                VALUES (
                    'POL-2026-1003', 1, 'POLICY_BOUND', DATE '2026-03-01', 1440.00, CAST('{"channel": "web_portal"}' AS JSONB)
                )
                ON CONFLICT DO NOTHING
                """,
            ],
        )

        benefits_and_premiums = [
            ("POL-2026-1001", "AH", "HealthShield-2026", "Silver Plus", "Base Plan Benefit", 5400.00, mc_elena),
            ("POL-2026-1001", "AH", "HealthShield-2026", "Silver Plus", "Dental & Vision", 540.00, mc_elena),
            ("POL-2026-1002", "AH", "HealthShield-2026", "Gold Premier", "Base Plan Benefit", 7800.00, mc_elena),
            ("POL-2026-1002", "AH", "HealthShield-2026", "Gold Premier", "Critical Illness", 960.00, mc_elena),
            ("POL-2026-1003", "LIFE", "LifeGuard-2026", "Term 20 Level", "Base Plan Benefit", 1200.00, mc_marcus),
            ("POL-2026-1003", "LIFE", "LifeGuard-2026", "Term 20 Level", "Accidental Death", 240.00, mc_marcus),
            ("POL-2026-2001", "AH", "HealthShield-2026", "Silver Plus", "Base Plan Benefit", 5400.00, None),
            ("POL-2026-2002", "AH", "HealthShield-2026", "Bronze Essential", "Base Plan Benefit", 3600.00, None),
        ]
        for cnum, lob, series, plan, rname, prem, mc_id in benefits_and_premiums:
            conn.execute(
                text(
                    """
                    INSERT INTO ContractBenefit (
                        ContractNumber, LineOfBusiness, SeriesName, PlanName, RiderName, PolicyCountContribution
                    )
                    VALUES (:cnum, :lob, :series, :plan, :rname, 1)
                    ON CONFLICT DO NOTHING
                    """
                ),
                {"cnum": cnum, "lob": lob, "series": series, "plan": plan, "rname": rname},
            )
            if mc_id is not None:
                exec_statements(
                    conn,
                    [
                        """
                        INSERT INTO ContractPremium (
                            ContractNumber, RiderName, PremiumCode, AppSignDate, AnnualizedPremium, ProcessDate
                        )
                        VALUES (:cnum, :rname, 'ANNUAL', DATE '2026-01-15', :prem, DATE '2026-01-15')
                        ON CONFLICT DO NOTHING
                        """,
                        """
                        INSERT INTO Premium_MgmtContract (
                            ContractNumber, RiderName, PremiumCode, AppSignDate,
                            ManagerContractID, Amount, CommissionRate, CommissionScheduleCode
                        )
                        VALUES (
                            :cnum, :rname, 'ANNUAL', DATE '2026-01-15',
                            :mc_id, ROUND(CAST(:prem AS NUMERIC) * 0.10, 2), 0.100, 'COMM-STD-10'
                        )
                        ON CONFLICT DO NOTHING
                        """,
                    ],
                    {"cnum": cnum, "rname": rname, "prem": prem, "mc_id": mc_id},
                )

        invoices = [
            ("INV-2026-001", bacct_hudson, cust_ids["Claire"], date(2026, 11, 20), date(2026, 11, 30), date(2026, 11, 1), "POL-2026-1001", 495.00),
            ("INV-2026-002", bacct_hudson, cust_ids["Sofia"], None, date(2026, 12, 31), date(2026, 12, 1), "POL-2026-1002", 730.00),
            ("INV-2026-003", bacct_hudson, cust_ids["Priya"], None, date(2026, 12, 31), date(2026, 12, 1), "POL-2026-1003", 120.00),
        ]
        for inv_no, bid, cid, paid_dt, due_dt, run_dt, cnum, amt in invoices:
            exec_statements(
                conn,
                [
                    """
                    INSERT INTO Invoice (InvoiceNumber, BillingAccountID, CustomerID, PaidDate, DueDate, RunDate)
                    VALUES (:inv, :bid, :cid, :paid, :due, :run)
                    ON CONFLICT DO NOTHING
                    """,
                    """
                    INSERT INTO InvoiceDetail (
                        InvoiceNumber, BillingAccountID, InvoiceLineNumber,
                        ContractNumber, DetailID, ConversionPendingFlag, PaidAheadFlag, PremiumSubTotal
                    )
                    VALUES (:inv, :bid, 1, :cnum, 'LN-01', FALSE, FALSE, :amt)
                    ON CONFLICT DO NOTHING
                    """,
                    """
                    INSERT INTO InvoiceDetailActivity (
                        InvoiceNumber, BillingAccountID, InvoiceLineNumber,
                        ActivitySequenceNo, ActivityTypeCode, ActivityDate, ActivityAmount
                    )
                    VALUES (:inv, :bid, 1, 1, 'BILLED', :run, :amt)
                    ON CONFLICT DO NOTHING
                    """,
                ],
                {"inv": inv_no, "bid": bid, "cid": cid, "paid": paid_dt, "due": due_dt, "run": run_dt, "cnum": cnum, "amt": amt},
            )

        exec_statements(
            conn,
            [
                """
                INSERT INTO Claim (
                    ClaimNumber, ClaimDate, SettlementDate, ClaimStatusCode, TotalClaimedAmount, TotalPaidAmount
                )
                VALUES
                    ('CLM-2026-001', DATE '2026-06-12', DATE '2026-06-28', 'SETTLED', 4200.00, 3850.00),
                    ('CLM-2026-002', DATE '2026-12-05', NULL, 'OPEN', 9100.00, 0.00)
                ON CONFLICT DO NOTHING
                """,
                """
                INSERT INTO Claimant_Participant (ContractNumber, ClaimNumber, ClaimantCustomerID, ParticipantCustomerID)
                VALUES
                    ('POL-2026-1001', 'CLM-2026-001', :c_claire, :c_claire),
                    ('POL-2026-1002', 'CLM-2026-002', :c_sofia, :c_sofia)
                ON CONFLICT DO NOTHING
                """,
                """
                INSERT INTO ClaimEvent (
                    ClaimNumber, FinancialInstitutionID, EventSequenceNo, EventTypeCode, EventDate, PayoutAmount
                )
                VALUES ('CLM-2026-001', :fi_id, 1, 'PAYOUT_DISBURSED', DATE '2026-06-28', 3850.00)
                ON CONFLICT DO NOTHING
                """,
                """
                INSERT INTO ClaimNote (
                    ClaimNumber, NoteSequenceNo, ContractNumber, AuthorAssociateID,
                    NoteBody, ExtractedEntities, NoteSearchVector
                )
                VALUES (
                    'CLM-2026-002', 1, 'POL-2026-1002', :assoc_id,
                    'Outpatient orthopedic procedure submitted; awaiting itemized hospital invoice.',
                    CAST('{"procedure": "orthopedic", "status": "awaiting_invoice"}' AS JSONB),
                    to_tsvector('english', 'Outpatient orthopedic procedure submitted awaiting itemized hospital invoice')
                )
                ON CONFLICT DO NOTHING
                """,
            ],
            {"c_claire": cust_ids["Claire"], "c_sofia": cust_ids["Sofia"], "fi_id": fi_id, "assoc_id": assoc_1},
        )

    with engine.connect().execution_options(isolation_level="AUTOCOMMIT") as conn:
        conn.execute(text("REFRESH MATERIALIZED VIEW CONCURRENTLY mv_AccountBillingSummary"))
        conn.execute(text("REFRESH MATERIALIZED VIEW CONCURRENTLY mv_ProductClaimRiskSummary"))

        print("=== Seed Complete ===")
        for tbl in [
            "Account_h",
            "ProductPlan_h",
            "ProductRider_h",
            "Customer",
            "Contract_h",
            "ContractUnderwriting",
            "Invoice",
            "Claim",
        ]:
            cnt = conn.execute(text(f"SELECT COUNT(*) FROM {tbl}")).scalar_one()
            print(f"  {tbl:<22} {cnt} rows")

        print("\n=== mv_AccountBillingSummary ===")
        for r in conn.execute(
            text("SELECT AccountName, AnnualizedPremium, NoOutstandingInvoices FROM mv_AccountBillingSummary")
        ):
            print(" ", dict(r._mapping))

        print("\n=== mv_ProductClaimRiskSummary ===")
        for r in conn.execute(
            text(
                "SELECT LineOfBusiness, PlanName, StatutoryStateCode, PolicyCount, TotalAnnualizedPremium, TotalPaidAmount FROM mv_ProductClaimRiskSummary"
            )
        ):
            print(" ", dict(r._mapping))


if __name__ == "__main__":
    seed_all()
