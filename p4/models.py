from __future__ import annotations

import os
from datetime import date, timedelta
from decimal import Decimal
from typing import Any, Optional

from sqlalchemy import (
    BigInteger,
    Boolean,
    CHAR,
    Date,
    ForeignKey,
    ForeignKeyConstraint,
    Identity,
    Integer,
    Numeric,
    String,
    create_engine,
    event,
    select,
    text,
)
from sqlalchemy.dialects.postgresql import JSONB, TSVECTOR
from sqlalchemy.orm import (
    DeclarativeBase,
    Mapped,
    Session,
    joinedload,
    load_only,
    mapped_column,
    relationship,
    selectinload,
    sessionmaker,
)
from sqlalchemy.pool import QueuePool

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg://postgres:password@localhost:5432/db",
)

engine = create_engine(
    DATABASE_URL,
    poolclass=QueuePool,
    pool_size=5,
    max_overflow=10,
    pool_timeout=30,
    pool_recycle=1800,
    pool_pre_ping=True,
)

SessionLocal = sessionmaker(bind=engine, autoflush=False, expire_on_commit=False)


class Base(DeclarativeBase):
    pass


class Address(Base):
    __tablename__ = "address"

    address_id: Mapped[int] = mapped_column("addressid", Integer, Identity(always=True), primary_key=True)
    line1: Mapped[str] = mapped_column("addressline1", String(100), nullable=False)
    line2: Mapped[Optional[str]] = mapped_column("addressline2", String(100))
    zip_code: Mapped[str] = mapped_column("zipcode", String(10), nullable=False)
    county_code: Mapped[str] = mapped_column("countycode", CHAR(5), nullable=False)
    state_code: Mapped[str] = mapped_column("statecode", CHAR(2), nullable=False)


class GovernmentAgency(Base):
    __tablename__ = "governmentagency"

    agency_id: Mapped[str] = mapped_column("agencyid", String(20), primary_key=True)
    agency_name: Mapped[str] = mapped_column("agencyname", String(100), nullable=False)
    address_id: Mapped[Optional[int]] = mapped_column("addressid", Integer, ForeignKey("address.addressid"))

    address: Mapped[Optional[Address]] = relationship()


class ProductSeries(Base):
    __tablename__ = "productseries_h"

    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), primary_key=True)
    series_name: Mapped[str] = mapped_column("seriesname", String(50), primary_key=True)
    description: Mapped[Optional[str]] = mapped_column("description", String(255))


class RateTier(Base):
    __tablename__ = "ratetier"
    __table_args__ = (
        ForeignKeyConstraint(
            ["lineofbusiness", "seriesname"],
            ["productseries_h.lineofbusiness", "productseries_h.seriesname"],
        ),
    )

    series_name: Mapped[str] = mapped_column("seriesname", String(50), primary_key=True)
    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), primary_key=True)
    rate_tier_code: Mapped[str] = mapped_column("ratetiercode", String(20), primary_key=True)
    tier_multiplier: Mapped[Optional[Decimal]] = mapped_column("tiermultiplier", Numeric(6, 3))


class ProductPlan(Base):
    __tablename__ = "productplan_h"
    __table_args__ = (
        ForeignKeyConstraint(
            ["lineofbusiness", "seriesname"],
            ["productseries_h.lineofbusiness", "productseries_h.seriesname"],
        ),
    )

    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), primary_key=True)
    series_name: Mapped[str] = mapped_column("seriesname", String(50), primary_key=True)
    plan_name: Mapped[str] = mapped_column("planname", String(50), primary_key=True)
    ratebook_location_code: Mapped[Optional[str]] = mapped_column("ratebooklocationcode", String(30))
    plan_code: Mapped[Optional[str]] = mapped_column("plancode", String(30))
    description: Mapped[Optional[str]] = mapped_column("description", String(255))
    benefit: Mapped[Optional[str]] = mapped_column("benefit", String(30))
    annualized_premium: Mapped[Optional[Decimal]] = mapped_column("annualizedpremium", Numeric(12, 2))

    riders: Mapped[list["ProductRider"]] = relationship(back_populates="plan")
    filings: Mapped[list["ProductPlanAgency"]] = relationship(back_populates="plan")


class ProductPlanAgency(Base):
    __tablename__ = "productplan_governmentagency"
    __table_args__ = (
        ForeignKeyConstraint(
            ["lineofbusiness", "seriesname", "planname"],
            ["productplan_h.lineofbusiness", "productplan_h.seriesname", "productplan_h.planname"],
        ),
    )

    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), primary_key=True)
    series_name: Mapped[str] = mapped_column("seriesname", String(50), primary_key=True)
    plan_name: Mapped[str] = mapped_column("planname", String(50), primary_key=True)
    agency_id: Mapped[str] = mapped_column(
        "agencyid", String(20), ForeignKey("governmentagency.agencyid"), primary_key=True
    )
    filing_approval_date: Mapped[Optional[date]] = mapped_column("filingapprovaldate", Date)

    plan: Mapped[ProductPlan] = relationship(back_populates="filings")
    agency: Mapped[GovernmentAgency] = relationship()


class ProductRider(Base):
    __tablename__ = "productrider_h"
    __table_args__ = (
        ForeignKeyConstraint(
            ["lineofbusiness", "seriesname", "planname"],
            ["productplan_h.lineofbusiness", "productplan_h.seriesname", "productplan_h.planname"],
        ),
    )

    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), primary_key=True)
    series_name: Mapped[str] = mapped_column("seriesname", String(50), primary_key=True)
    plan_name: Mapped[str] = mapped_column("planname", String(50), primary_key=True)
    rider_name: Mapped[str] = mapped_column("ridername", String(50), primary_key=True)
    ratebook_location_code: Mapped[Optional[str]] = mapped_column("ratebooklocationcode", String(30))
    description: Mapped[Optional[str]] = mapped_column("description", String(255))
    annualized_premium: Mapped[Optional[Decimal]] = mapped_column("annualizedpremium", Numeric(12, 2))

    plan: Mapped[ProductPlan] = relationship(back_populates="riders")


class Account(Base):
    __tablename__ = "account_h"

    account_id: Mapped[int] = mapped_column("accountid", Integer, Identity(always=True), primary_key=True)
    account_name: Mapped[str] = mapped_column("accountname", String(100), nullable=False)
    account_name2: Mapped[Optional[str]] = mapped_column("accountname2", String(100))
    address_id: Mapped[int] = mapped_column("addressid", Integer, ForeignKey("address.addressid"), nullable=False)
    company_code: Mapped[str] = mapped_column("companycode", CHAR(4), nullable=False)
    tax_id_number: Mapped[Optional[str]] = mapped_column("taxidnumber", String(15))
    number_of_employees: Mapped[Optional[int]] = mapped_column("numberofemployees", Integer)
    activity_status: Mapped[Optional[str]] = mapped_column("activitystatus", String(30))
    group_number: Mapped[Optional[str]] = mapped_column("groupnumber", String(25))
    industry_description: Mapped[Optional[str]] = mapped_column("industrydescription", String(255))

    address: Mapped[Address] = relationship()
    eligibilities: Mapped[list["AccountEligibility"]] = relationship(back_populates="account")
    billing_links: Mapped[list["AccountBillingAccount"]] = relationship(back_populates="account")
    contracts: Mapped[list["Contract"]] = relationship(back_populates="account")


class AccountEligibility(Base):
    __tablename__ = "accounteligibility"

    account_id: Mapped[int] = mapped_column(
        "accountid", Integer, ForeignKey("account_h.accountid"), primary_key=True
    )
    eligibility_code: Mapped[str] = mapped_column("eligibilitycode", String(30), primary_key=True)
    effective_date: Mapped[Optional[date]] = mapped_column("effectivedate", Date)

    account: Mapped[Account] = relationship(back_populates="eligibilities")


class BillingAccount(Base):
    __tablename__ = "billingaccount_h"

    billing_account_id: Mapped[int] = mapped_column(
        "billingaccountid", Integer, Identity(always=True), primary_key=True
    )
    bacct_name: Mapped[str] = mapped_column("bacctname", String(100), nullable=False)
    bacct_name2: Mapped[Optional[str]] = mapped_column("bacctname2", String(100))
    billing_address_id: Mapped[int] = mapped_column(
        "billingaddressid", Integer, ForeignKey("address.addressid"), nullable=False
    )
    group_number: Mapped[Optional[str]] = mapped_column("groupnumber", String(25))
    tax_id_number: Mapped[Optional[str]] = mapped_column("taxidnumber", String(15))
    geo_code: Mapped[Optional[str]] = mapped_column("geocode", String(10))
    online_billing_flag: Mapped[Optional[bool]] = mapped_column("onlinebillingflag", Boolean)


class AccountBillingAccount(Base):
    __tablename__ = "account_billingaccount"

    account_id: Mapped[int] = mapped_column(
        "accountid", Integer, ForeignKey("account_h.accountid"), primary_key=True
    )
    billing_account_id: Mapped[int] = mapped_column(
        "billingaccountid", Integer, ForeignKey("billingaccount_h.billingaccountid"), primary_key=True
    )
    relationship_type: Mapped[str] = mapped_column("relationshiptype", String(25), primary_key=True)
    start_date: Mapped[date] = mapped_column("startdate", Date, primary_key=True)
    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), primary_key=True)
    account_type: Mapped[str] = mapped_column("accounttype", String(30), primary_key=True)
    billing_frequency: Mapped[Optional[str]] = mapped_column("billingfrequency", String(30))

    account: Mapped[Account] = relationship(back_populates="billing_links")
    billing_account: Mapped[BillingAccount] = relationship()


class Customer(Base):
    __tablename__ = "customer"

    customer_id: Mapped[int] = mapped_column("customerid", Integer, Identity(always=True), primary_key=True)
    last_name: Mapped[str] = mapped_column("custlastname", String(50), nullable=False)
    first_name: Mapped[str] = mapped_column("custfirstname", String(50), nullable=False)
    middle_initial: Mapped[Optional[str]] = mapped_column("custmiddleinitial", CHAR(1))
    suffix: Mapped[Optional[str]] = mapped_column("custsuffix", String(10))
    dob: Mapped[date] = mapped_column("custdob", Date, nullable=False)
    email: Mapped[Optional[str]] = mapped_column("custemailaddress", String(100))
    gender: Mapped[Optional[str]] = mapped_column("gender", CHAR(1))
    ssn_tin: Mapped[Optional[str]] = mapped_column("ssn_tin", String(15))
    ssn_type: Mapped[Optional[str]] = mapped_column("ssntype", String(10))
    preferred_language: Mapped[Optional[str]] = mapped_column("preferredlanguage", String(30))
    start_date: Mapped[Optional[date]] = mapped_column("startdate", Date)
    extended_attributes: Mapped[Optional[dict[str, Any]]] = mapped_column("customerextendedattributes", JSONB)

    addresses: Mapped[list["CustomerAddress"]] = relationship(back_populates="customer")
    memberships: Mapped[list["AccountMember"]] = relationship(back_populates="customer")
    payment_instruments: Mapped[list["PaymentInstrument"]] = relationship(back_populates="customer")

    @property
    def full_name(self) -> str:
        return f"{self.first_name} {self.last_name}"

    @property
    def age(self) -> int:
        today = date.today()
        return today.year - self.dob.year - ((today.month, today.day) < (self.dob.month, self.dob.day))


class CustomerAddress(Base):
    __tablename__ = "customeraddress"

    customer_id: Mapped[int] = mapped_column(
        "customerid", Integer, ForeignKey("customer.customerid"), primary_key=True
    )
    address_id: Mapped[int] = mapped_column(
        "addressid", Integer, ForeignKey("address.addressid"), primary_key=True
    )
    annual_start_date: Mapped[date] = mapped_column("annualstartdate", Date, primary_key=True)
    address_type_code: Mapped[Optional[str]] = mapped_column("addresstypecode", String(20))
    seasonal_residency_flag: Mapped[Optional[bool]] = mapped_column("seasonalresidencyflag", Boolean)

    customer: Mapped[Customer] = relationship(back_populates="addresses")
    address: Mapped[Address] = relationship()


class AccountMember(Base):
    __tablename__ = "account_member"

    account_id: Mapped[int] = mapped_column(
        "accountid", Integer, ForeignKey("account_h.accountid"), primary_key=True
    )
    customer_id: Mapped[int] = mapped_column(
        "customerid", Integer, ForeignKey("customer.customerid"), primary_key=True
    )
    start_date: Mapped[date] = mapped_column("startdate", Date, primary_key=True)
    department: Mapped[Optional[str]] = mapped_column("custbacctdepartment", String(30))

    customer: Mapped[Customer] = relationship(back_populates="memberships")
    account: Mapped[Account] = relationship()


class PaymentInstrument(Base):
    __tablename__ = "paymentinstrument"

    payment_instrument_id: Mapped[int] = mapped_column(
        "paymentinstrumentid", Integer, Identity(always=True), primary_key=True
    )
    customer_id: Mapped[Optional[int]] = mapped_column(
        "customerid", Integer, ForeignKey("customer.customerid")
    )
    financial_institution_id: Mapped[Optional[int]] = mapped_column("financialinstitutionid", Integer)
    payment_method_type: Mapped[str] = mapped_column("paymentmethodtype", String(20), nullable=False)
    card_type: Mapped[Optional[str]] = mapped_column("cardtype", String(30))
    card_no_masked: Mapped[Optional[str]] = mapped_column("creditcardnomasked", String(30))
    active_flag: Mapped[Optional[bool]] = mapped_column("activeflag", Boolean, default=True)

    customer: Mapped[Optional[Customer]] = relationship(back_populates="payment_instruments")


class DocumentArtifact(Base):
    __tablename__ = "documentartifact"

    document_id: Mapped[str] = mapped_column("documentid", String(20), primary_key=True)
    document_class: Mapped[str] = mapped_column("documentclass", String(30), nullable=False)
    document_type: Mapped[str] = mapped_column("documenttype", String(30), nullable=False)
    mime_type: Mapped[str] = mapped_column("mimetype", String(50), nullable=False)
    s3_bucket_name: Mapped[str] = mapped_column("s3bucketname", String(100), nullable=False)
    s3_object_key: Mapped[str] = mapped_column("s3objectkey", String(255), nullable=False)
    storage_uri: Mapped[str] = mapped_column("storageuri", String(500), nullable=False)
    file_size_bytes: Mapped[Optional[int]] = mapped_column("filesizebytes", BigInteger)
    file_hash_sha256: Mapped[Optional[str]] = mapped_column("filehashsha256", CHAR(64))
    date_received: Mapped[date] = mapped_column("datereceived", Date, nullable=False)
    processed_date: Mapped[Optional[date]] = mapped_column("processeddate", Date)
    extracted_metadata: Mapped[Optional[dict[str, Any]]] = mapped_column("extractedmetadata", JSONB)
    search_vector: Mapped[Optional[Any]] = mapped_column("searchvector", TSVECTOR, deferred=True)


class ManagerContract(Base):
    __tablename__ = "managercontract"

    manager_contract_id: Mapped[int] = mapped_column(
        "managercontractid", Integer, Identity(always=True), primary_key=True
    )
    sit_code: Mapped[str] = mapped_column("sitcode", String(15), nullable=False)
    company_code: Mapped[str] = mapped_column("companycode", CHAR(4), nullable=False)
    writing_number: Mapped[str] = mapped_column("writingnumber", String(25), nullable=False)
    level: Mapped[str] = mapped_column("level", String(10), nullable=False)
    issue_date: Mapped[date] = mapped_column("issuedate", Date, nullable=False)
    contract_type: Mapped[Optional[str]] = mapped_column("contracttype", String(30))
    commission_code: Mapped[Optional[str]] = mapped_column("commissioncode", String(30))
    role: Mapped[Optional[str]] = mapped_column("role", String(25))


class Contract(Base):
    __tablename__ = "contract_h"
    __table_args__ = (
        ForeignKeyConstraint(
            ["lineofbusiness", "seriesname", "planname"],
            ["productplan_h.lineofbusiness", "productplan_h.seriesname", "productplan_h.planname"],
        ),
    )

    contract_number: Mapped[str] = mapped_column("contractnumber", String(25), primary_key=True)
    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), nullable=False)
    series_name: Mapped[str] = mapped_column("seriesname", String(50), nullable=False)
    plan_name: Mapped[str] = mapped_column("planname", String(50), nullable=False)
    account_id: Mapped[Optional[int]] = mapped_column("accountid", Integer, ForeignKey("account_h.accountid"))
    individual_company_code: Mapped[Optional[str]] = mapped_column("individualcompanycode", CHAR(4))
    default_payment_instrument_id: Mapped[Optional[int]] = mapped_column(
        "defaultpaymentinstrumentid", Integer, ForeignKey("paymentinstrument.paymentinstrumentid")
    )
    activity_status: Mapped[Optional[str]] = mapped_column("activitystatus", String(30))
    activity_status_date: Mapped[Optional[date]] = mapped_column("activitystatusdate", Date)
    coverage_type: Mapped[Optional[str]] = mapped_column("coveragetype", String(30))
    billing_method: Mapped[Optional[str]] = mapped_column("billingmethod", String(30))
    effective_date: Mapped[Optional[date]] = mapped_column("effectivedate", Date)
    substandard_rate: Mapped[Optional[Decimal]] = mapped_column("substandardrate", Numeric(6, 3))
    statutory_state_code: Mapped[Optional[str]] = mapped_column("statutorystatecode", CHAR(2))
    extended_json: Mapped[Optional[dict[str, Any]]] = mapped_column("policymasterextendedjson", JSONB)

    account: Mapped[Optional[Account]] = relationship(back_populates="contracts")
    plan: Mapped[ProductPlan] = relationship()
    parties: Mapped[list["ContractingPartyInRole"]] = relationship(back_populates="contract")
    benefits: Mapped[list["ContractBenefit"]] = relationship(back_populates="contract")
    underwriting_records: Mapped[list["ContractUnderwriting"]] = relationship(back_populates="contract")
    ah_policy: Mapped[Optional["AHPolicy"]] = relationship(back_populates="contract", uselist=False)
    life_policy: Mapped[Optional["LifePolicy"]] = relationship(back_populates="contract", uselist=False)
    invoice_details: Mapped[list["InvoiceDetail"]] = relationship(back_populates="contract")


class ContractingPartyInRole(Base):
    __tablename__ = "contractingpartyinrole"

    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("contract_h.contractnumber"), primary_key=True
    )
    customer_id: Mapped[int] = mapped_column(
        "customerid", Integer, ForeignKey("customer.customerid"), primary_key=True
    )
    role: Mapped[str] = mapped_column("role", String(25), primary_key=True)
    effective_date: Mapped[Optional[date]] = mapped_column("effectivedate", Date)

    contract: Mapped[Contract] = relationship(back_populates="parties")
    customer: Mapped[Customer] = relationship()


class ContractUnderwriting(Base):
    __tablename__ = "contractunderwriting"

    underwriter: Mapped[str] = mapped_column("underwriter", String(30), primary_key=True)
    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("contract_h.contractnumber"), primary_key=True
    )
    decision_code: Mapped[Optional[str]] = mapped_column("decisioncode", String(20))
    decision_date: Mapped[Optional[date]] = mapped_column("decisiondate", Date)

    contract: Mapped[Contract] = relationship(back_populates="underwriting_records")
    images: Mapped[list["UnderWritingImage"]] = relationship(back_populates="underwriting")


class UnderWritingImage(Base):
    __tablename__ = "underwritingimage"
    __table_args__ = (
        ForeignKeyConstraint(
            ["underwriter", "contractnumber"],
            ["contractunderwriting.underwriter", "contractunderwriting.contractnumber"],
        ),
    )

    underwriter: Mapped[str] = mapped_column("underwriter", String(30), primary_key=True)
    contract_number: Mapped[str] = mapped_column("contractnumber", String(25), primary_key=True)
    document_id: Mapped[str] = mapped_column(
        "documentid", String(20), ForeignKey("documentartifact.documentid"), primary_key=True
    )
    review_status: Mapped[Optional[str]] = mapped_column("reviewstatus", String(20))

    underwriting: Mapped[ContractUnderwriting] = relationship(back_populates="images")
    document: Mapped[DocumentArtifact] = relationship()


class AHPolicy(Base):
    __tablename__ = "ahpolicy"

    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("contract_h.contractnumber"), primary_key=True
    )
    elimination_period_days: Mapped[Optional[int]] = mapped_column("eliminationperioddays", Integer)
    benefit_period_months: Mapped[Optional[int]] = mapped_column("benefitperiodmonths", Integer)

    contract: Mapped[Contract] = relationship(back_populates="ah_policy")
    events: Mapped[list["AHPolicyEvent"]] = relationship(back_populates="policy")


class AHPolicyEvent(Base):
    __tablename__ = "ahpolicyevent"

    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("ahpolicy.contractnumber"), primary_key=True
    )
    event_sequence_no: Mapped[int] = mapped_column("eventsequenceno", Integer, primary_key=True)
    event_type_code: Mapped[str] = mapped_column("eventtypecode", String(25), nullable=False)
    event_effective_date: Mapped[date] = mapped_column("eventeffectivedate", Date, primary_key=True)
    event_amount: Mapped[Optional[Decimal]] = mapped_column("eventamount", Numeric(12, 2))
    event_attributes_json: Mapped[Optional[dict[str, Any]]] = mapped_column("eventattributesjson", JSONB)

    policy: Mapped[AHPolicy] = relationship(back_populates="events")


class LifePolicy(Base):
    __tablename__ = "lifepolicy"

    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("contract_h.contractnumber"), primary_key=True
    )
    principal: Mapped[Optional[Decimal]] = mapped_column("principal", Numeric(12, 2))
    interest_rate: Mapped[Optional[Decimal]] = mapped_column("interestrate", Numeric(6, 3))
    billing_code: Mapped[Optional[str]] = mapped_column("billingcode", String(30))
    paid_to_date: Mapped[Optional[date]] = mapped_column("paidtodate", Date)
    last_activity_date: Mapped[Optional[date]] = mapped_column("lastactivitydate", Date)
    legal_last_name: Mapped[Optional[str]] = mapped_column("legallastname", String(50))
    legal_first_name: Mapped[Optional[str]] = mapped_column("legalfirstname", String(50))
    cash_value: Mapped[Optional[Decimal]] = mapped_column("cashvalue", Numeric(12, 2))

    contract: Mapped[Contract] = relationship(back_populates="life_policy")
    events: Mapped[list["LifePolicyEvent"]] = relationship(back_populates="policy")


class LifePolicyEvent(Base):
    __tablename__ = "lifepolicyevent"

    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("lifepolicy.contractnumber"), primary_key=True
    )
    event_sequence_no: Mapped[int] = mapped_column("eventsequenceno", Integer, primary_key=True)
    event_type_code: Mapped[str] = mapped_column("eventtypecode", String(25), nullable=False)
    event_effective_date: Mapped[date] = mapped_column("eventeffectivedate", Date, primary_key=True)
    event_amount: Mapped[Optional[Decimal]] = mapped_column("eventamount", Numeric(12, 2))
    event_attributes_json: Mapped[Optional[dict[str, Any]]] = mapped_column("eventattributesjson", JSONB)

    policy: Mapped[LifePolicy] = relationship(back_populates="events")


class ContractBenefit(Base):
    __tablename__ = "contractbenefit"
    __table_args__ = (
        ForeignKeyConstraint(
            ["lineofbusiness", "seriesname", "planname", "ridername"],
            [
                "productrider_h.lineofbusiness",
                "productrider_h.seriesname",
                "productrider_h.planname",
                "productrider_h.ridername",
            ],
        ),
    )

    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("contract_h.contractnumber"), primary_key=True
    )
    line_of_business: Mapped[str] = mapped_column("lineofbusiness", String(20), nullable=False)
    series_name: Mapped[str] = mapped_column("seriesname", String(50), nullable=False)
    plan_name: Mapped[str] = mapped_column("planname", String(50), nullable=False)
    rider_name: Mapped[str] = mapped_column("ridername", String(50), primary_key=True)
    policy_count_contribution: Mapped[Optional[int]] = mapped_column("policycountcontribution", Integer, default=1)

    contract: Mapped[Contract] = relationship(back_populates="benefits")
    rider: Mapped[ProductRider] = relationship()
    premiums: Mapped[list["ContractPremium"]] = relationship(back_populates="benefit")


class ContractPremium(Base):
    __tablename__ = "contractpremium"
    __table_args__ = (
        ForeignKeyConstraint(
            ["contractnumber", "ridername"],
            ["contractbenefit.contractnumber", "contractbenefit.ridername"],
        ),
    )

    contract_number: Mapped[str] = mapped_column("contractnumber", String(25), primary_key=True)
    rider_name: Mapped[str] = mapped_column("ridername", String(50), primary_key=True)
    premium_code: Mapped[str] = mapped_column("premiumcode", String(15), primary_key=True)
    app_sign_date: Mapped[date] = mapped_column("appsigndate", Date, primary_key=True)
    annualized_premium: Mapped[Optional[Decimal]] = mapped_column("annualizedpremium", Numeric(12, 2))
    process_date: Mapped[Optional[date]] = mapped_column("processdate", Date)

    benefit: Mapped[ContractBenefit] = relationship(back_populates="premiums")
    commissions: Mapped[list["PremiumMgmtContract"]] = relationship(back_populates="contract_premium")


class PremiumMgmtContract(Base):
    __tablename__ = "premium_mgmtcontract"
    __table_args__ = (
        ForeignKeyConstraint(
            ["contractnumber", "ridername", "premiumcode", "appsigndate"],
            [
                "contractpremium.contractnumber",
                "contractpremium.ridername",
                "contractpremium.premiumcode",
                "contractpremium.appsigndate",
            ],
        ),
    )

    contract_number: Mapped[str] = mapped_column("contractnumber", String(25), primary_key=True)
    rider_name: Mapped[str] = mapped_column("ridername", String(50), primary_key=True)
    premium_code: Mapped[str] = mapped_column("premiumcode", String(15), primary_key=True)
    app_sign_date: Mapped[date] = mapped_column("appsigndate", Date, primary_key=True)
    manager_contract_id: Mapped[int] = mapped_column(
        "managercontractid", Integer, ForeignKey("managercontract.managercontractid"), primary_key=True
    )
    amount: Mapped[Optional[Decimal]] = mapped_column("amount", Numeric(12, 2))
    commission_rate: Mapped[Optional[Decimal]] = mapped_column("commissionrate", Numeric(6, 3))
    commission_schedule_code: Mapped[Optional[str]] = mapped_column("commissionschedulecode", String(20))

    contract_premium: Mapped[ContractPremium] = relationship(back_populates="commissions")
    manager_contract: Mapped[ManagerContract] = relationship()


class Invoice(Base):
    __tablename__ = "invoice"

    invoice_number: Mapped[str] = mapped_column("invoicenumber", String(25), primary_key=True)
    billing_account_id: Mapped[int] = mapped_column(
        "billingaccountid", Integer, ForeignKey("billingaccount_h.billingaccountid"), primary_key=True
    )
    customer_id: Mapped[Optional[int]] = mapped_column("customerid", Integer, ForeignKey("customer.customerid"))
    paid_date: Mapped[Optional[date]] = mapped_column("paiddate", Date)
    due_date: Mapped[Optional[date]] = mapped_column("duedate", Date)
    run_date: Mapped[Optional[date]] = mapped_column("rundate", Date)

    billing_account: Mapped[BillingAccount] = relationship()
    customer: Mapped[Optional[Customer]] = relationship()
    details: Mapped[list["InvoiceDetail"]] = relationship(back_populates="invoice")


class InvoiceDetail(Base):
    __tablename__ = "invoicedetail"
    __table_args__ = (
        ForeignKeyConstraint(
            ["invoicenumber", "billingaccountid"],
            ["invoice.invoicenumber", "invoice.billingaccountid"],
        ),
    )

    invoice_number: Mapped[str] = mapped_column("invoicenumber", String(25), primary_key=True)
    billing_account_id: Mapped[int] = mapped_column("billingaccountid", Integer, primary_key=True)
    invoice_line_number: Mapped[int] = mapped_column("invoicelinenumber", Integer, primary_key=True)
    contract_number: Mapped[str] = mapped_column(
        "contractnumber", String(25), ForeignKey("contract_h.contractnumber"), nullable=False
    )
    detail_id: Mapped[Optional[str]] = mapped_column("detailid", String(20))
    conversion_pending_flag: Mapped[Optional[bool]] = mapped_column("conversionpendingflag", Boolean, default=False)
    paid_ahead_flag: Mapped[Optional[bool]] = mapped_column("paidaheadflag", Boolean, default=False)
    premium_subtotal: Mapped[Optional[Decimal]] = mapped_column("premiumsubtotal", Numeric(12, 2))

    invoice: Mapped[Invoice] = relationship(back_populates="details")
    contract: Mapped[Contract] = relationship(back_populates="invoice_details")
    activities: Mapped[list["InvoiceDetailActivity"]] = relationship(back_populates="detail")


class InvoiceDetailActivity(Base):
    __tablename__ = "invoicedetailactivity"
    __table_args__ = (
        ForeignKeyConstraint(
            ["invoicenumber", "billingaccountid", "invoicelinenumber"],
            [
                "invoicedetail.invoicenumber",
                "invoicedetail.billingaccountid",
                "invoicedetail.invoicelinenumber",
            ],
        ),
    )

    invoice_number: Mapped[str] = mapped_column("invoicenumber", String(25), primary_key=True)
    billing_account_id: Mapped[int] = mapped_column("billingaccountid", Integer, primary_key=True)
    invoice_line_number: Mapped[int] = mapped_column("invoicelinenumber", Integer, primary_key=True)
    activity_sequence_no: Mapped[int] = mapped_column("activitysequenceno", Integer, primary_key=True)
    activity_type_code: Mapped[str] = mapped_column("activitytypecode", String(25), nullable=False)
    activity_date: Mapped[date] = mapped_column("activitydate", Date, primary_key=True)
    activity_amount: Mapped[Optional[Decimal]] = mapped_column("activityamount", Numeric(12, 2))

    detail: Mapped[InvoiceDetail] = relationship(back_populates="activities")


def get_contracts_with_details(session: Session, status: Optional[str] = None) -> list[Contract]:
    stmt = (
        select(Contract)
        .options(
            joinedload(Contract.account),
            joinedload(Contract.plan),
            selectinload(Contract.parties).joinedload(ContractingPartyInRole.customer),
            selectinload(Contract.benefits).joinedload(ContractBenefit.rider),
            selectinload(Contract.benefits).selectinload(ContractBenefit.premiums),
            selectinload(Contract.underwriting_records)
            .selectinload(ContractUnderwriting.images)
            .joinedload(UnderWritingImage.document),
            selectinload(Contract.invoice_details).joinedload(InvoiceDetail.invoice),
        )
        .order_by(Contract.contract_number)
    )
    if status:
        stmt = stmt.where(Contract.activity_status == status)
    return list(session.scalars(stmt).unique().all())


def get_customer_directory(session: Session) -> list[Customer]:
    stmt = (
        select(Customer)
        .options(
            load_only(
                Customer.customer_id,
                Customer.first_name,
                Customer.last_name,
                Customer.dob,
                Customer.gender,
                Customer.email,
                Customer.extended_attributes,
            ),
            selectinload(Customer.addresses).joinedload(CustomerAddress.address),
            selectinload(Customer.memberships).joinedload(AccountMember.account),
            selectinload(Customer.payment_instruments),
        )
        .order_by(Customer.customer_id)
    )
    return list(session.scalars(stmt).unique().all())


def fetch_unpaid_invoices(session: Session, billing_account_id: Optional[int] = None) -> list[Invoice]:
    stmt = (
        select(Invoice)
        .options(joinedload(Invoice.billing_account), joinedload(Invoice.customer))
        .where(Invoice.paid_date.is_(None))
        .order_by(Invoice.due_date)
    )
    if billing_account_id is not None:
        stmt = stmt.where(Invoice.billing_account_id == billing_account_id)
    return list(session.scalars(stmt).all())


def fetch_billing_summary() -> list[dict[str, Any]]:
    with engine.connect() as conn:
        rows = conn.execute(
            text(
                """
                SELECT accountid, accountname, companycode, annualizedpremium,
                       nooutstandinginvoices, lastinvoicepaiddate, lastbillcount
                FROM mv_accountbillingsummary
                ORDER BY accountid
                """
            )
        )
        return [dict(r._mapping) for r in rows]


def fetch_product_risk_summary() -> list[dict[str, Any]]:
    with engine.connect() as conn:
        rows = conn.execute(
            text(
                """
                SELECT lineofbusiness, seriesname, planname, statutorystatecode,
                       policycount, totalannualizedpremium, totalclaimcount,
                       totalclaimedamount, totalpaidamount
                FROM mv_productclaimrisksummary
                ORDER BY lineofbusiness, planname, statutorystatecode
                """
            )
        )
        return [dict(r._mapping) for r in rows]


def refresh_materialized_views() -> None:
    with engine.connect().execution_options(isolation_level="AUTOCOMMIT") as conn:
        conn.execute(text("REFRESH MATERIALIZED VIEW CONCURRENTLY mv_accountbillingsummary"))
        conn.execute(text("REFRESH MATERIALIZED VIEW CONCURRENTLY mv_productclaimrisksummary"))


def bind_policy_transaction(
    contract_number: str,
    underwriter: str,
    decision_code: str,
    substandard_rate: float = 1.0,
    manager_contract_id: Optional[int] = None,
) -> dict[str, Any]:
    today = date.today()
    rate_dec = Decimal(str(round(substandard_rate, 3)))
    total_annual = Decimal("0.00")
    invoice_number: Optional[str] = None

    with SessionLocal() as session:
        with session.begin():
            contract = session.scalars(
                select(Contract)
                .options(
                    joinedload(Contract.plan),
                    joinedload(Contract.account).selectinload(Account.billing_links),
                    selectinload(Contract.parties).joinedload(ContractingPartyInRole.customer),
                    selectinload(Contract.benefits).joinedload(ContractBenefit.rider),
                    joinedload(Contract.ah_policy),
                    joinedload(Contract.life_policy),
                )
                .where(Contract.contract_number == contract_number)
            ).unique().one()

            uw = session.get(ContractUnderwriting, (underwriter, contract_number))
            if uw is None:
                uw = ContractUnderwriting(
                    underwriter=underwriter,
                    contract_number=contract_number,
                    decision_code=decision_code,
                    decision_date=today,
                )
                session.add(uw)
            else:
                uw.decision_code = decision_code
                uw.decision_date = today

            contract.activity_status_date = today
            contract.substandard_rate = rate_dec

            if decision_code.upper() == "DECLINED":
                contract.activity_status = "DECLINED"
            else:
                contract.activity_status = "ACTIVE"
                contract.effective_date = contract.effective_date or today

                if manager_contract_id is None:
                    mc = session.scalars(
                        select(ManagerContract).order_by(ManagerContract.manager_contract_id).limit(1)
                    ).first()
                    if mc is None:
                        raise ValueError("No ManagerContract found for commission split.")
                    manager_contract_id = mc.manager_contract_id

                base_plan_prem = contract.plan.annualized_premium or Decimal("0.00")
                for benefit in contract.benefits:
                    raw_prem = (
                        base_plan_prem
                        if benefit.rider_name == "Base Plan Benefit"
                        else (benefit.rider.annualized_premium or Decimal("0.00"))
                    )
                    adj_prem = (raw_prem * rate_dec).quantize(Decimal("0.01"))
                    total_annual += adj_prem

                    cp = ContractPremium(
                        contract_number=contract_number,
                        rider_name=benefit.rider_name,
                        premium_code="ANNUAL",
                        app_sign_date=today,
                        annualized_premium=adj_prem,
                        process_date=today,
                    )
                    session.merge(cp)

                    comm = PremiumMgmtContract(
                        contract_number=contract_number,
                        rider_name=benefit.rider_name,
                        premium_code="ANNUAL",
                        app_sign_date=today,
                        manager_contract_id=manager_contract_id,
                        amount=(adj_prem * Decimal("0.10")).quantize(Decimal("0.01")),
                        commission_rate=Decimal("0.100"),
                        commission_schedule_code="COMM-STD-10",
                    )
                    session.merge(comm)

                primary_party = contract.parties[0].customer if contract.parties else None
                if contract.line_of_business == "AH":
                    if contract.ah_policy is None:
                        session.add(
                            AHPolicy(
                                contract_number=contract_number,
                                elimination_period_days=30,
                                benefit_period_months=24,
                            )
                        )
                    session.merge(
                        AHPolicyEvent(
                            contract_number=contract_number,
                            event_sequence_no=1,
                            event_type_code="POLICY_BOUND",
                            event_effective_date=today,
                            event_amount=total_annual,
                            event_attributes_json={
                                "decision": decision_code,
                                "substandard_rate": float(rate_dec),
                            },
                        )
                    )
                else:
                    if contract.life_policy is None:
                        session.add(
                            LifePolicy(
                                contract_number=contract_number,
                                principal=Decimal("500000.00"),
                                interest_rate=Decimal("0.000"),
                                billing_code="MONTHLY",
                                paid_to_date=today,
                                last_activity_date=today,
                                legal_last_name=primary_party.last_name if primary_party else None,
                                legal_first_name=primary_party.first_name if primary_party else None,
                                cash_value=Decimal("0.00"),
                            )
                        )
                    session.merge(
                        LifePolicyEvent(
                            contract_number=contract_number,
                            event_sequence_no=1,
                            event_type_code="POLICY_BOUND",
                            event_effective_date=today,
                            event_amount=total_annual,
                            event_attributes_json={
                                "decision": decision_code,
                                "substandard_rate": float(rate_dec),
                            },
                        )
                    )

                billing_link = next(
                    (
                        bl
                        for bl in (contract.account.billing_links if contract.account else [])
                        if bl.line_of_business == contract.line_of_business
                    ),
                    None,
                )
                if billing_link is None:
                    first_bacct = session.scalars(select(BillingAccount).limit(1)).first()
                    billing_account_id = first_bacct.billing_account_id if first_bacct else None
                else:
                    billing_account_id = billing_link.billing_account_id

                if billing_account_id is not None:
                    monthly_due = (total_annual / Decimal("12")).quantize(Decimal("0.01"))
                    suffix = contract_number.split("-")[-1]
                    invoice_number = f"INV-{today.year}-{suffix}"

                    session.merge(
                        Invoice(
                            invoice_number=invoice_number,
                            billing_account_id=billing_account_id,
                            customer_id=primary_party.customer_id if primary_party else None,
                            paid_date=None,
                            due_date=today + timedelta(days=30),
                            run_date=today,
                        )
                    )
                    session.merge(
                        InvoiceDetail(
                            invoice_number=invoice_number,
                            billing_account_id=billing_account_id,
                            invoice_line_number=1,
                            contract_number=contract_number,
                            detail_id="LN-01",
                            conversion_pending_flag=False,
                            paid_ahead_flag=False,
                            premium_subtotal=monthly_due,
                        )
                    )
                    session.merge(
                        InvoiceDetailActivity(
                            invoice_number=invoice_number,
                            billing_account_id=billing_account_id,
                            invoice_line_number=1,
                            activity_sequence_no=1,
                            activity_type_code="INITIAL_BIND_BILL",
                            activity_date=today,
                            activity_amount=monthly_due,
                        )
                    )

    if decision_code.upper() != "DECLINED":
        refresh_materialized_views()

    return {
        "contract_number": contract_number,
        "status": "DECLINED" if decision_code.upper() == "DECLINED" else "ACTIVE",
        "total_annual_premium": float(total_annual),
        "invoice_number": invoice_number,
    }


if __name__ == "__main__":
    queries: list[str] = []

    @event.listens_for(engine, "before_cursor_execute")
    def _count_queries(_conn, _cursor, statement, _params, _ctx, _execmany):
        queries.append(statement)

    with SessionLocal() as session:
        contracts = get_contracts_with_details(session)
        print(f"Loaded {len(contracts)} contracts + all nested relations in {len(queries)} SQL statements (no N+1):")
        for c in contracts:
            insured = c.parties[0].customer.full_name if c.parties else "N/A"
            riders = [b.rider_name for b in c.benefits]
            print(f"  {c.contract_number} | {c.activity_status:<10} | {insured:<16} | {c.plan_name} | riders={riders}")

        unpaid = fetch_unpaid_invoices(session)
        print(f"\nUnpaid invoices (via partial index predicate PaidDate IS NULL): {len(unpaid)}")
        for inv in unpaid:
            print(f"  {inv.invoice_number} | due={inv.due_date} | acct={inv.billing_account.bacct_name}")

    print("\nEXPLAIN ANALYZE (Unpaid Invoices Query):")
    with engine.connect() as conn:
        for row in conn.execute(
            text(
                "EXPLAIN ANALYZE SELECT invoicenumber, billingaccountid, duedate "
                "FROM invoice WHERE paiddate IS NULL ORDER BY duedate"
            )
        ):
            print(" ", row[0])
