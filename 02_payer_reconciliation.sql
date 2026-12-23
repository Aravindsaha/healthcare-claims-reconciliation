-- Aravind Buyankar: final Exercise 070 submission (format preserved).
SELECT
    COALESCE(h.payer_name,i.payer_name) AS payer_name,
    COUNT(*) AS total_claims,
    COUNT(CASE WHEN h.claim_reference = i.claim_reference THEN 1 END) AS matched_claims,
    COUNT(CASE WHEN i.claim_reference IS NULL THEN 1 END) AS billing_only_claims,
    COUNT(CASE WHEN h.claim_reference IS NULL THEN 1 END) AS payment_only_claims,
    COUNT(CASE WHEN h.claim_reference = i.claim_reference AND (h.expected_amount IS NULL OR i.paid_amount IS NULL) THEN 1 END) AS matched_missing_amounts,
    COUNT(CASE WHEN h.claim_reference = i.claim_reference AND (h.expected_amount IS NOT NULL AND i.paid_amount IS NOT NULL) THEN 1 END) AS comparable_claims,
    COUNT(CASE WHEN h.claim_reference = i.claim_reference AND (h.expected_amount IS NOT NULL AND i.paid_amount IS NOT NULL) AND (h.expected_amount = i.paid_amount) THEN 1 END) AS exact_matches,
    COUNT(CASE WHEN h.claim_reference = i.claim_reference AND (h.expected_amount IS NOT NULL AND i.paid_amount IS NOT NULL) AND (h.expected_amount > i.paid_amount) THEN 1 END) AS underpaid_claims,
    COUNT(CASE WHEN h.claim_reference = i.claim_reference AND (h.expected_amount IS NOT NULL AND i.paid_amount IS NOT NULL) AND (h.expected_amount < i.paid_amount) THEN 1 END) AS overpaid_claims,
    COALESCE(SUM(h.expected_amount),0) AS total_expected_amount,
    COALESCE(SUM(i.paid_amount),0) AS total_paid_amount,
    COALESCE(SUM(ABS(CASE WHEN (h.expected_amount > i.paid_amount) THEN (h.expected_amount - i.paid_amount) END)),0) AS total_underpayment_amount,
    COALESCE(SUM(ABS(CASE WHEN (h.expected_amount < i.paid_amount) THEN (h.expected_amount - i.paid_amount) END)),0) AS total_overpayment_amount,
    COALESCE(SUM(ABS((h.expected_amount - i.paid_amount))),0) AS gross_discrepancy_amount
FROM hospital_billing AS h
FULL OUTER JOIN insurance_payments AS i
    ON h.claim_reference = i.claim_reference
GROUP BY COALESCE(h.payer_name,i.payer_name)
ORDER BY gross_discrepancy_amount DESC,
         total_claims DESC,
         payer_name ASC;
