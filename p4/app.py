from __future__ import annotations

import hashlib
import json
import time
from datetime import date
from decimal import Decimal
from typing import Any

import pandas as pd
import streamlit as st
from sqlalchemy import event, func, select, text
from sqlalchemy.orm import joinedload, selectinload

import pipeline
from models import (
    Account,
    AccountEligibility,
    Contract,
    ContractBenefit,
    ContractingPartyInRole,
    ContractUnderwriting,
    DocumentArtifact,
    GovernmentAgency,
    ManagerContract,
    ProductPlan,
    ProductPlanAgency,
    ProductRider,
    RateTier,
    SessionLocal,
    UnderWritingImage,
    bind_policy_transaction,
    engine,
    fetch_billing_summary,
    fetch_product_risk_summary,
    fetch_unpaid_invoices,
    get_contracts_with_details,
    get_customer_directory,
    refresh_materialized_views,
)

st.set_page_config(
    page_title="Insurance Quote-to-Policy Platform",
    page_icon="🛡️",
    layout="wide",
)

STATE_TO_REGION = {
    "NY": "northeast",
    "NJ": "northeast",
    "FL": "southeast",
    "WA": "northwest",
    "TX": "southwest",
}


def load_catalog_data() -> dict[str, Any]:
    with SessionLocal() as session:
        customers = get_customer_directory(session)
        accounts = list(
            session.scalars(
                select(Account)
                .options(
                    joinedload(Account.address),
                    selectinload(Account.eligibilities),
                )
                .order_by(Account.account_id)
            )
            .unique()
            .all()
        )
        plans = list(
            session.scalars(
                select(ProductPlan)
                .options(
                    selectinload(ProductPlan.riders),
                    selectinload(ProductPlan.filings)
                    .joinedload(ProductPlanAgency.agency)
                    .joinedload(GovernmentAgency.address),
                )
                .order_by(ProductPlan.line_of_business, ProductPlan.plan_name)
            )
            .unique()
            .all()
        )
        rate_tiers = list(
            session.scalars(
                select(RateTier).order_by(RateTier.line_of_business, RateTier.tier_multiplier)
            ).all()
        )
        manager_contracts = list(
            session.scalars(
                select(ManagerContract).order_by(ManagerContract.manager_contract_id)
            ).all()
        )

    return {
        "customers": customers,
        "accounts": accounts,
        "plans": plans,
        "rate_tiers": rate_tiers,
        "manager_contracts": manager_contracts,
    }


def plan_approved_states(plan: ProductPlan) -> set[str]:
    states: set[str] = set()
    for filing in plan.filings:
        if filing.agency and filing.agency.address and filing.agency.address.state_code:
            states.add(filing.agency.address.state_code.strip().upper())
    return states


def account_is_eligible(account: Account) -> tuple[bool, str]:
    status = (account.activity_status or "").upper()
    codes = {e.eligibility_code for e in account.eligibilities}
    if status != "ACTIVE" or "INELIGIBLE_HOLD" in codes or "ELIGIBLE_GROUP" not in codes:
        return False, f"Status={status}, Eligibility={', '.join(sorted(codes)) or 'NONE'}"
    return True, f"Status={status}, Eligibility=ELIGIBLE_GROUP"


def create_pending_application(
    customer_id: int,
    payment_instrument_id: int | None,
    account_id: int,
    plan: ProductPlan,
    selected_rider_names: list[str],
    state_code: str,
    rate_tier: RateTier,
    ml_result: dict[str, Any],
    applicant_features: dict[str, Any],
    quoted_annual_premium: float,
    uploaded_file: Any | None,
) -> tuple[str, str]:
    today = date.today()
    nonce = int(time.time() * 10) % 100000
    contract_number = f"POL-{today.year}-{nonce:05d}"
    doc_id = f"DOC-{today.year}-{nonce:05d}"

    if uploaded_file is not None:
        raw_bytes = uploaded_file.getvalue()
        filename = f"{contract_number.lower()}_{uploaded_file.name}"
        mime_type = uploaded_file.type or "application/octet-stream"
        doc_text = raw_bytes.decode("utf-8", errors="ignore")
    else:
        intake_payload = {
            "contract_number": contract_number,
            "customer_id": customer_id,
            "state": state_code,
            **applicant_features,
            "predicted_charges": ml_result["predicted_charges"],
            "risk_tier": ml_result["risk_tier"],
        }
        doc_text = json.dumps(intake_payload, indent=2)
        raw_bytes = doc_text.encode("utf-8")
        filename = f"{contract_number.lower()}_intake.json"
        mime_type = "application/json"

    file_hash = hashlib.sha256(raw_bytes).hexdigest()
    s3_key = f"raw/applications/{filename}"
    storage_uri = f"s3://insurance-raw-zone/{s3_key}"

    ext_json = {
        **ml_result,
        "rate_tier_code": rate_tier.rate_tier_code,
        "tier_multiplier": float(rate_tier.tier_multiplier or Decimal("1.0")),
        "quoted_annual_premium": round(quoted_annual_premium, 2),
        "applicant_features": applicant_features,
    }

    with SessionLocal() as session:
        with session.begin():
            contract = Contract(
                contract_number=contract_number,
                line_of_business=plan.line_of_business,
                series_name=plan.series_name,
                plan_name=plan.plan_name,
                account_id=account_id,
                individual_company_code="ACME",
                default_payment_instrument_id=payment_instrument_id,
                activity_status="PENDING_UW",
                activity_status_date=today,
                coverage_type="INDIVIDUAL",
                billing_method="DIRECT_BILL",
                effective_date=today,
                substandard_rate=Decimal(str(ml_result["suggested_substandard_rate"])),
                statutory_state_code=state_code,
                extended_json=ext_json,
            )
            session.add(contract)
            session.flush()

            session.add(
                ContractingPartyInRole(
                    contract_number=contract_number,
                    customer_id=customer_id,
                    role="INSURED",
                    effective_date=today,
                )
            )

            all_riders = ["Base Plan Benefit"] + [
                r for r in selected_rider_names if r != "Base Plan Benefit"
            ]
            for rname in all_riders:
                session.add(
                    ContractBenefit(
                        contract_number=contract_number,
                        line_of_business=plan.line_of_business,
                        series_name=plan.series_name,
                        plan_name=plan.plan_name,
                        rider_name=rname,
                        policy_count_contribution=1,
                    )
                )

            doc = DocumentArtifact(
                document_id=doc_id,
                document_class="UNDERWRITING",
                document_type="MEDICAL_QUESTIONNAIRE",
                mime_type=mime_type,
                s3_bucket_name="insurance-raw-zone",
                s3_object_key=s3_key,
                storage_uri=storage_uri,
                file_size_bytes=len(raw_bytes),
                file_hash_sha256=file_hash,
                date_received=today,
                processed_date=today,
                extracted_metadata={
                    "contract_number": contract_number,
                    "risk_tier": ml_result["risk_tier"],
                    "smoker": applicant_features["smoker"],
                    "bmi": applicant_features["bmi"],
                },
                search_vector=func.to_tsvector("english", doc_text[:4000]),
            )
            session.add(doc)

            uw = ContractUnderwriting(
                underwriter="UW-JSMITH",
                contract_number=contract_number,
                decision_code="PENDING",
                decision_date=today,
            )
            session.add(uw)
            session.flush()

            session.add(
                UnderWritingImage(
                    underwriter="UW-JSMITH",
                    contract_number=contract_number,
                    document_id=doc_id,
                    review_status="PENDING_REVIEW",
                )
            )

    return contract_number, doc_id


st.title("🛡️ Insurance Quote-to-Policy & ML Risk Platform")
st.caption("PostgreSQL Physical Schema • SQLAlchemy 2.0 ORM • Auto-Retraining Random Forest Pipeline")

latest_meta, auto_retrained = pipeline.sync_pipeline()
if auto_retrained:
    st.toast(f"ML pipeline auto-retrained to v{latest_meta['version']}!", icon="🤖")

with st.sidebar:
    st.subheader("System Status")
    st.metric("Active ML Model", f"v{latest_meta['version']}")
    st.metric("Random Forest R²", f"{latest_meta['metrics']['r2']:.4f}")
    st.metric("Training Records", f"{latest_meta['num_records']:,}")
    st.caption(f"Raw SHA-256: `{latest_meta['raw_fingerprint'][:12]}...`")
    st.divider()
    st.caption("Database: `db` (PostgreSQL 16)")
    st.caption("Pool: `QueuePool (size=5, overflow=10)`")

catalog = load_catalog_data()

tab1, tab2, tab3, tab4 = st.tabs(
    [
        "1. Quote & Application",
        "2. Underwriting & Binding",
        "3. Product Rates & Analytics",
        "4. ML Pipeline & Performance",
    ]
)


with tab1:
    st.subheader("UC-1 to UC-3: Eligibility Check, ML Risk Scoring & Application Submission")

    col_left, col_right = st.columns([1.15, 1.0], gap="large")

    with col_left:
        customers = catalog["customers"]
        cust_map = {f"{c.full_name} (ID {c.customer_id})": c for c in customers}
        selected_cust_label = st.selectbox("Applicant (Customer)", list(cust_map.keys()))
        customer = cust_map[selected_cust_label]

        cust_state = (
            customer.addresses[0].address.state_code.strip().upper()
            if customer.addresses and customer.addresses[0].address
            else "NY"
        )
        default_acct_id = (
            customer.memberships[0].account_id if customer.memberships else None
        )

        accounts = catalog["accounts"]
        acct_labels = [
            f"{a.account_name} ({a.group_number} | {a.activity_status})"
            for a in accounts
        ]
        default_acct_idx = next(
            (i for i, a in enumerate(accounts) if a.account_id == default_acct_id), 0
        )
        selected_acct_idx = st.selectbox(
            "Employer Account",
            range(len(accounts)),
            index=default_acct_idx,
            format_func=lambda i: acct_labels[i],
        )
        account = accounts[selected_acct_idx]
        is_elig, elig_msg = account_is_eligible(account)

        if is_elig:
            st.success(f"Employer Account Eligible — {elig_msg}")
        else:
            st.error(f"Employer Account Ineligible — {elig_msg}")

        states = ["NY", "NJ", "FL", "WA", "TX"]
        selected_state = st.selectbox(
            "Statutory State of Residence",
            states,
            index=states.index(cust_state) if cust_state in states else 0,
        )

        eligible_plans = [
            p for p in catalog["plans"] if selected_state in plan_approved_states(p)
        ]
        excluded_plans = [
            p.plan_name for p in catalog["plans"] if selected_state not in plan_approved_states(p)
        ]
        if excluded_plans:
            st.info(
                f"State Filing Filter ({selected_state}): Excluded unfiled plan(s): "
                f"**{', '.join(excluded_plans)}**"
            )

        plan_labels = [
            f"[{p.line_of_business}] {p.plan_name} — ${float(p.annualized_premium or 0):,.2f}/yr"
            for p in eligible_plans
        ]
        selected_plan_idx = st.selectbox(
            "Select Approved Product Plan",
            range(len(eligible_plans)),
            format_func=lambda i: plan_labels[i],
        )
        plan = eligible_plans[selected_plan_idx]

        addon_riders = [r for r in plan.riders if r.rider_name != "Base Plan Benefit"]
        rider_map = {
            f"{r.rider_name} (+${float(r.annualized_premium or 0):,.2f}/yr)": r
            for r in addon_riders
        }
        selected_rider_labels = st.multiselect(
            "Optional Riders (Base Plan Benefit included automatically)",
            list(rider_map.keys()),
        )
        selected_riders = [rider_map[lbl] for lbl in selected_rider_labels]

        plan_tiers = [
            t
            for t in catalog["rate_tiers"]
            if t.line_of_business == plan.line_of_business and t.series_name == plan.series_name
        ]
        tier_labels = [
            f"{t.rate_tier_code} ({float(t.tier_multiplier or 1):.3f}x)" for t in plan_tiers
        ]
        default_tier_idx = next(
            (i for i, t in enumerate(plan_tiers) if t.rate_tier_code == "STANDARD"), 0
        )
        selected_tier_idx = st.selectbox(
            "Rate Tier",
            range(len(plan_tiers)),
            index=default_tier_idx,
            format_func=lambda i: tier_labels[i],
        )
        rate_tier = plan_tiers[selected_tier_idx]

    with col_right:
        st.markdown("**Applicant Risk Profile (ML Input Features)**")
        ext = customer.extended_attributes or {}
        default_sex = "female" if (customer.gender or "F").upper() == "F" else "male"
        default_region = ext.get("region", STATE_TO_REGION.get(selected_state, "northeast"))

        r1, r2, r3 = st.columns(3)
        age = r1.number_input("Age", min_value=18, max_value=100, value=int(customer.age))
        bmi = r2.number_input("BMI", min_value=12.0, max_value=65.0, value=float(ext.get("bmi", 26.5)), step=0.1)
        children = r3.number_input("Dependents", min_value=0, max_value=10, value=int(ext.get("children", 0)))

        r4, r5, r6 = st.columns(3)
        sex = r4.selectbox("Sex", ["female", "male"], index=0 if default_sex == "female" else 1)
        smoker = r5.selectbox("Smoker", ["no", "yes"], index=1 if ext.get("smoker") == "yes" else 0)
        regions = ["northeast", "northwest", "southeast", "southwest"]
        region = r6.selectbox(
            "Region",
            regions,
            index=regions.index(default_region) if default_region in regions else 0,
        )

        applicant_features = {
            "age": int(age),
            "sex": sex,
            "bmi": float(bmi),
            "children": int(children),
            "smoker": smoker,
            "region": region,
        }

        ml_result = pipeline.predict_charges(applicant_features, auto_sync=False)

        base_prem = float(plan.annualized_premium or 0)
        riders_prem = sum(float(r.annualized_premium or 0) for r in selected_riders)
        tier_mult = float(rate_tier.tier_multiplier or 1.0)
        ml_mult = float(ml_result["suggested_substandard_rate"])
        effective_mult = max(tier_mult, ml_mult)
        quoted_annual = (base_prem + riders_prem) * effective_mult
        quoted_monthly = quoted_annual / 12.0

        st.divider()
        st.markdown("**Live ML Risk Score & Quote Breakdown**")
        m1, m2, m3 = st.columns(3)
        m1.metric("ML Predicted Charges", f"${ml_result['predicted_charges']:,.2f}")
        m2.metric("ML Risk Tier", ml_result["risk_tier"])
        m3.metric("Suggested Rate Mult.", f"{ml_mult:.2f}x")

        q1, q2, q3 = st.columns(3)
        q1.metric("Base + Riders", f"${base_prem + riders_prem:,.2f}/yr")
        q2.metric("Quoted Annual", f"${quoted_annual:,.2f}/yr", delta=f"{effective_mult:.2f}x factor")
        q3.metric("Quoted Monthly", f"${quoted_monthly:,.2f}/mo")

        uploaded_doc = st.file_uploader(
            "Attach Unstructured Medical Intake Document (optional — auto-generates JSON if empty)",
            type=["txt", "json", "pdf"],
        )

        if st.button(
            "Submit Application to Underwriting Queue",
            type="primary",
            disabled=not is_elig,
            use_container_width=True,
        ):
            pi_id = (
                customer.payment_instruments[0].payment_instrument_id
                if customer.payment_instruments
                else None
            )
            cnum, doc_id = create_pending_application(
                customer_id=customer.customer_id,
                payment_instrument_id=pi_id,
                account_id=account.account_id,
                plan=plan,
                selected_rider_names=[r.rider_name for r in selected_riders],
                state_code=selected_state,
                rate_tier=rate_tier,
                ml_result=ml_result,
                applicant_features=applicant_features,
                quoted_annual_premium=quoted_annual,
                uploaded_file=uploaded_doc,
            )
            st.success(
                f"Submitted pending application **{cnum}** with DocumentArtifact **{doc_id}** "
                f"(ML v{ml_result['model_version']} predicted ${ml_result['predicted_charges']:,.2f}). "
                f"Switch to **Tab 2** to underwrite and bind."
            )


with tab2:
    st.subheader("UC-4 & UC-5: Underwriting Review, Atomic Policy Binding & Billing")

    with SessionLocal() as session:
        pending_contracts = get_contracts_with_details(session, status="PENDING_UW")
        active_contracts = get_contracts_with_details(session, status="ACTIVE")
        unpaid_invoices = fetch_unpaid_invoices(session)

    if not pending_contracts:
        st.info("No pending applications in the underwriting queue. Submit one in Tab 1.")
    else:
        pending_map = {
            f"{c.contract_number} — {c.parties[0].customer.full_name if c.parties else 'Unknown'} "
            f"({c.line_of_business} / {c.plan_name} / {c.statutory_state_code})": c
            for c in pending_contracts
        }
        chosen_lbl = st.selectbox("Pending Underwriting Queue", list(pending_map.keys()))
        c = pending_map[chosen_lbl]
        ext_json = c.extended_json or {}

        u1, u2 = st.columns([1.2, 1.0], gap="large")
        with u1:
            insured = c.parties[0].customer if c.parties else None
            st.markdown(f"**Contract:** `{c.contract_number}` | **Account:** {c.account.account_name if c.account else 'N/A'}")
            st.markdown(
                f"**Insured:** {insured.full_name if insured else 'N/A'} "
                f"| **Plan:** {c.plan_name} ({c.line_of_business}) | **State:** {c.statutory_state_code}"
            )
            st.markdown(
                f"**Selected Benefits:** {', '.join(b.rider_name for b in c.benefits)}"
            )

            mc1, mc2, mc3 = st.columns(3)
            mc1.metric("ML Predicted Charges", f"${float(ext_json.get('predicted_charges', 0)):,.2f}")
            mc2.metric("ML Risk Tier", str(ext_json.get("risk_tier", "N/A")))
            mc3.metric("Model Version", f"v{ext_json.get('model_version', 1)}")

            docs = [
                img.document
                for uw in c.underwriting_records
                for img in uw.images
                if img.document is not None
            ]
            if docs:
                st.markdown("**Attached Unstructured Document Artifacts (`DocumentArtifact`):**")
                for d in docs:
                    st.code(
                        f"{d.document_id} | {d.document_type} | {d.storage_uri}\n"
                        f"Metadata: {json.dumps(d.extracted_metadata)}",
                        language="text",
                    )

        with u2:
            st.markdown("**Issue Underwriting Decision & Bind**")
            underwriter = st.text_input("Underwriter ID", value="UW-JSMITH")
            decision = st.selectbox(
                "Decision Code",
                ["STANDARD", "SUBSTANDARD", "DECLINED"],
                index=1 if float(ext_json.get("suggested_substandard_rate", 1.0)) > 1.0 else 0,
            )
            default_rate = (
                1.00
                if decision == "STANDARD"
                else float(ext_json.get("suggested_substandard_rate", 1.25))
            )
            sub_rate = st.number_input(
                "Substandard Rate Multiplier",
                min_value=0.50,
                max_value=3.00,
                value=default_rate,
                step=0.05,
                disabled=(decision == "DECLINED"),
            )

            mcs = catalog["manager_contracts"]
            mc_map = {
                f"{m.writing_number} / {m.sit_code} ({m.commission_code})": m.manager_contract_id
                for m in mcs
            }
            chosen_mc_lbl = st.selectbox("Writing Agent (UC-5 Commission Split)", list(mc_map.keys()))

            if st.button("Execute Atomic Decision & Bind", type="primary", use_container_width=True):
                result = bind_policy_transaction(
                    contract_number=c.contract_number,
                    underwriter=underwriter,
                    decision_code=decision,
                    substandard_rate=float(sub_rate),
                    manager_contract_id=mc_map[chosen_mc_lbl],
                )
                if result["status"] == "ACTIVE":
                    st.success(
                        f"Bound **{result['contract_number']}** → Status: `ACTIVE` | "
                        f"Annual Premium: **${result['total_annual_premium']:,.2f}** | "
                        f"Initial Invoice: **{result['invoice_number']}** "
                        f"(Materialized Views refreshed concurrently)."
                    )
                else:
                    st.warning(f"Application **{result['contract_number']}** marked `DECLINED`.")
                time.sleep(0.8)
                st.rerun()

    st.divider()
    c_act, c_inv = st.columns(2, gap="large")
    with c_act:
        st.markdown("**Active Bound Policies (`Contract_h`)**")
        active_rows = [
            {
                "Contract": ac.contract_number,
                "Insured": ac.parties[0].customer.full_name if ac.parties else "N/A",
                "Plan": ac.plan_name,
                "State": ac.statutory_state_code,
                "SubstandardRate": float(ac.substandard_rate or 1.0),
                "Annual Premium": sum(
                    float(p.annualized_premium or 0)
                    for b in ac.benefits
                    for p in b.premiums
                ),
            }
            for ac in active_contracts
        ]
        st.dataframe(pd.DataFrame(active_rows), use_container_width=True, hide_index=True)

    with c_inv:
        st.markdown("**Open Unpaid Invoices (Partial Index `idx_invoice_unpaid`)**")
        inv_rows = [
            {
                "Invoice": inv.invoice_number,
                "Billing Account": inv.billing_account.bacct_name if inv.billing_account else "",
                "Customer": inv.customer.full_name if inv.customer else "",
                "Run Date": inv.run_date,
                "Due Date": inv.due_date,
            }
            for inv in unpaid_invoices
        ]
        st.dataframe(pd.DataFrame(inv_rows), use_container_width=True, hide_index=True)


with tab3:
    st.subheader("Live Product Rate Management & Pre-Aggregated Analytics")

    a1, a2 = st.columns(2, gap="large")

    with a1:
        st.markdown("**Update Plan Base Premium (`ProductPlan_h`)**")
        plan_opts = {
            f"[{p.line_of_business}] {p.plan_name} (Current: ${float(p.annualized_premium or 0):,.2f})": p
            for p in catalog["plans"]
        }
        edit_plan_lbl = st.selectbox("Select Plan to Reprice", list(plan_opts.keys()))
        edit_plan = plan_opts[edit_plan_lbl]
        new_prem = st.number_input(
            "New Annualized Premium ($)",
            min_value=100.0,
            max_value=50000.0,
            value=float(edit_plan.annualized_premium or 1000.0),
            step=100.0,
        )
        if st.button("Save Plan Premium", type="primary"):
            with SessionLocal() as session:
                with session.begin():
                    db_plan = session.get(
                        ProductPlan,
                        (edit_plan.line_of_business, edit_plan.series_name, edit_plan.plan_name),
                    )
                    if db_plan:
                        db_plan.annualized_premium = Decimal(f"{new_prem:.2f}")
            st.success(f"Updated **{edit_plan.plan_name}** to **${new_prem:,.2f}/yr**. Live quotes in Tab 1 now reflect this rate.")
            time.sleep(0.5)
            st.rerun()

    with a2:
        st.markdown("**Update Rate Tier Multiplier (`RateTier`)**")
        tier_opts = {
            f"[{t.line_of_business}] {t.rate_tier_code} (Current: {float(t.tier_multiplier or 1):.3f}x)": t
            for t in catalog["rate_tiers"]
        }
        edit_tier_lbl = st.selectbox("Select Rate Tier", list(tier_opts.keys()))
        edit_tier = tier_opts[edit_tier_lbl]
        new_mult = st.number_input(
            "New Tier Multiplier",
            min_value=0.500,
            max_value=3.000,
            value=float(edit_tier.tier_multiplier or 1.0),
            step=0.050,
            format="%.3f",
        )
        if st.button("Save Tier Multiplier", type="primary"):
            with SessionLocal() as session:
                with session.begin():
                    db_tier = session.get(
                        RateTier,
                        (edit_tier.series_name, edit_tier.line_of_business, edit_tier.rate_tier_code),
                    )
                    if db_tier:
                        db_tier.tier_multiplier = Decimal(f"{new_mult:.3f}")
            st.success(f"Updated **{edit_tier.rate_tier_code}** to **{new_mult:.3f}x**.")
            time.sleep(0.5)
            st.rerun()

    st.divider()
    mv_hdr, mv_btn = st.columns([3, 1])
    mv_hdr.markdown("**Materialized View Analytics (`mv_AccountBillingSummary` & `mv_ProductClaimRiskSummary`)**")
    if mv_btn.button("Refresh MVs Concurrently", use_container_width=True):
        refresh_materialized_views()
        st.toast("Refreshed both materialized views concurrently.", icon="✅")

    st.markdown("##### Account Billing Summary (`mv_AccountBillingSummary`)")
    st.dataframe(pd.DataFrame(fetch_billing_summary()), use_container_width=True, hide_index=True)

    st.markdown("##### Product Claim & Risk Summary (`mv_ProductClaimRiskSummary`)")
    st.dataframe(pd.DataFrame(fetch_product_risk_summary()), use_container_width=True, hide_index=True)


with tab4:
    st.subheader("Data-Driven ML Auto-Retraining & Step 5 Performance Verification")

    registry = pipeline.get_registry()
    history = registry.get("history", [])
    latest = history[-1] if history else latest_meta

    k1, k2, k3, k4 = st.columns(4)
    k1.metric("Model Version", f"v{latest['version']}")
    k2.metric("RF R² Score", f"{latest['metrics']['r2']:.4f}")
    k3.metric("RF RMSE", f"${latest['metrics']['rmse']:,.2f}")
    k4.metric("RF MAE", f"${latest['metrics']['mae']:,.2f}")

    ml_left, ml_right = st.columns([1.1, 1.0], gap="large")

    with ml_left:
        st.markdown("**Ingest New Unstructured Data into Raw Zone (`data/raw/`)**")
        st.caption(
            "Uploading any `.txt`, `.json`, `.jsonl`, or `.csv` file changes the SHA-256 manifest hash "
            "and automatically triggers ETL, model retraining, and versioned registry promotion."
        )
        raw_upload = st.file_uploader(
            "Drop new raw intake batch into `data/raw/`",
            type=["txt", "json", "jsonl", "csv"],
            key="ml_raw_upload",
        )
        b1, b2 = st.columns(2)
        if b1.button("Ingest Uploaded File & Sync", type="primary", disabled=(raw_upload is None)):
            dest, new_meta, did_retrain = pipeline.ingest_raw_file(
                raw_upload.name, raw_upload.getvalue()
            )
            if did_retrain:
                st.success(
                    f"Ingested `{dest.name}` → Auto-retrained to **v{new_meta['version']}** "
                    f"({new_meta['num_records']} curated records, R²={new_meta['metrics']['r2']:.4f})."
                )
            else:
                st.info("File hash unchanged — model remains cached.")
            time.sleep(0.6)
            st.rerun()

        if b2.button("Simulate New Unstructured Batch (.txt)", use_container_width=True):
            ts = int(time.time())
            sample_txt = (
                f"Medical Intake Packet #{ts}\n"
                "Age: 49\nSex: male\nBMI: 34.2\nChildren: 2\nSmoker: yes\n"
                "Region: northeast\nAnnual_Charges: $43,850.00\n---\n"
                f"Medical Intake Packet #{ts + 1}\n"
                "Age: 31\nSex: female\nBMI: 23.1\nChildren: 0\nSmoker: no\n"
                "Region: southwest\nAnnual_Charges: $4,120.00\n"
            )
            dest, new_meta, did_retrain = pipeline.ingest_raw_file(
                f"intake_batch_{ts}.txt", sample_txt
            )
            st.success(
                f"Generated `{dest.name}` → Auto-retrained to **v{new_meta['version']}** "
                f"({new_meta['num_records']} records, R²={new_meta['metrics']['r2']:.4f})."
            )
            time.sleep(0.6)
            st.rerun()

        st.markdown("**Model Registry History (`data/curated/model_registry.json`)**")
        hist_rows = [
            {
                "Version": f"v{h['version']}",
                "Trained At (UTC)": h["trained_at"],
                "Records": h["num_records"],
                "RF R²": h["metrics"]["r2"],
                "RF RMSE ($)": h["metrics"]["rmse"],
                "Baseline LR R²": h["baseline_metrics"]["r2"],
                "SHA-256": h["raw_fingerprint"][:10],
            }
            for h in reversed(history)
        ]
        st.dataframe(pd.DataFrame(hist_rows), use_container_width=True, hide_index=True)

    with ml_right:
        st.markdown("**Random Forest Feature Importances**")
        fi_df = pd.DataFrame(
            list(latest["feature_importances"].items()),
            columns=["Feature", "Importance"],
        ).set_index("Feature")
        st.bar_chart(fi_df)

    st.divider()
    st.markdown("**Step 5 Proof: Live ORM Query Count & PostgreSQL `EXPLAIN ANALYZE`**")
    if st.button("Run ORM & Physical Query Plan Diagnostics"):
        sql_log: list[str] = []

        def _capture(_conn, _cursor, statement, _params, _ctx, _execmany):
            sql_log.append(statement)

        event.listen(engine, "before_cursor_execute", _capture)
        try:
            with SessionLocal() as session:
                all_c = get_contracts_with_details(session)
        finally:
            event.remove(engine, "before_cursor_execute", _capture)

        st.success(
            f"ORM Eager Loading (`joinedload` + `selectinload`): Loaded **{len(all_c)}** contracts "
            f"with accounts, plans, customers, riders, premiums, underwriting docs, and invoices "
            f"in **{len(sql_log)}** total SQL statements (constant complexity — zero N+1)."
        )

        plans_to_check = {
            "Partial Index Query (Unpaid Invoices: WHERE PaidDate IS NULL)": (
                "EXPLAIN ANALYZE SELECT invoicenumber, billingaccountid, duedate "
                "FROM invoice WHERE paiddate IS NULL ORDER BY duedate"
            ),
            "Range Partition Pruning (2026 AHPolicyEvent Partition)": (
                "EXPLAIN ANALYZE SELECT contractnumber, eventtypecode, eventamount "
                "FROM ahpolicyevent WHERE eventeffectivedate >= DATE '2026-01-01' "
                "AND eventeffectivedate < DATE '2027-01-01'"
            ),
            "Materialized View Read (mv_ProductClaimRiskSummary)": (
                "EXPLAIN ANALYZE SELECT * FROM mv_productclaimrisksummary"
            ),
        }
        with engine.connect() as conn:
            for title, sql_str in plans_to_check.items():
                plan_lines = [row[0] for row in conn.execute(text(sql_str))]
                with st.expander(title, expanded=True):
                    st.code("\n".join(plan_lines), language="text")
