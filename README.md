# Healthcare Claims Payment Reconciliation & Analytics

**Self-directed data analytics portfolio project | Aravind Buyankar**

A fictional hospital billing system and insurance payment system disagree. This project reconciles both extracts, produces a payer-level exception report, and identifies records that need investigation. All names and claim references are synthetic; this is not employer data or a production deployment.

![Payer reconciliation dashboard](dashboard.svg)

## Business objective
The payment integrity team needs to distinguish missing records, incomplete data, and actual differences between recorded expected and paid amounts. Management wants to prioritize payers by gross discrepancy, without losing payers appearing in only one source.

## Method
- Join the two 13-row extracts using a FULL OUTER JOIN on unique, non-null claim references.
- Combine payer names with COALESCE, assuming consistent payer identity for matching keys.
- Use conditional COUNT and SUM, ABS, and GROUP BY to calculate 15 payer-level measures.
- Preserve unknown amounts as NULL at claim level; report missingness separately. Zero is used only for empty monetary aggregates per the manager's specification.
- Sort by gross discrepancy, total claims, then payer name.

## Data
| Source | Grain | Rows | Key |
|---|---|---:|---|
| hospital_billing | One expected-amount record per claim | 13 | claim_reference |
| insurance_payments | One paid-amount record per claim | 13 | claim_reference |

All amounts are USD. See the [billing CSV](hospital_billing.csv), [payment CSV](insurance_payments.csv) and the [table definitions](01_setup.sql). Empty amounts in CSV represent SQL NULL, not zero.

## Findings
| KPI | Value | Definition |
|---|---:|---|
| Unique claim references | 17 | Union of source keys |
| Matched | 9 (52.9%) | Both systems contain reference |
| Unmatched | 8 (47.1%) | 4 billing-only + 4 payment-only |
| Comparable | 6 | Matched with both amounts recorded |
| Matched with incomplete amounts | 3 | One or both amounts missing |
| Exact financial matches | 3 | Equal recorded expected and paid amounts |
| Claims needing review | 14 (82.4%) | 8 unmatched + 3 incomplete + 3 discrepancies |
| Known gross discrepancy | $1,750 | $800 underpayment + $950 overpayment |
| Known net discrepancy | -$150 | Underpayment minus overpayment |

Northstar Health contributes $950 of the gross discrepancy; Meridian contributes $800 and has two matched claims with incomplete amounts despite a 100% matching rate. Harbor Mutual has $4,000 in recorded billing without a payment record; Prairie Shield has $2,500 in recorded payments without billing records. The difference between recorded source totals ($5,650) is not a confirmed loss.

**Recommendations:** investigate unmatched identifiers and source timing, verify the discrepancies against reimbursement terms and remittance records, resolve missing amounts, and monitor gross and net discrepancy separately. The proposed explanations require investigation; they are not proven causes.

## Reproduce
1. Create a new, empty PostgreSQL database or schema (do not load these training tables into a production database).
2. Run `01_setup.sql`, then `02_payer_reconciliation.sql`.
3. Run `03_quality_checks.sql`; the first three checks should return no rows, and the final control counts should be 17 joined, 13 billing, 13 payment, 9 matched.
4. Compare your query to [the output CSV](payer_reconciliation.csv).

The original final SQL submission is preserved. A lightweight independent validation and reproducible dashboard are also included:

```bash
python validate.py
python -m pip install -r requirements.txt
python dashboard.py
```

Validation passes using Python's SQLite (3.39+ with FULL OUTER JOIN support); native PostgreSQL execution has not been performed here. The dashboard is a Python-generated Power BI-style visualization, **not** a native Power BI file.

## Quality controls
- Unique claim reference constraints prevent accidental row multiplication.
- Matched claims must equal comparable plus matched missing amounts.
- Comparable claims must equal exact, underpaid and overpaid.
- Total claims must equal matched plus billing-only plus payment-only.
- Gross discrepancy must equal underpayment plus overpayment.
- Matched payer names must agree across extracts; source counts must reconcile.

## Limitations and next steps
Small synthetic extracts illustrate logic, not population-level performance. Real data may have multiple payments per claim, payer mapping differences, adjustments and reversals. In production, agree on the grain, define posting windows and pre-aggregate/validate records before joining. No losses or business impact are claimed.
