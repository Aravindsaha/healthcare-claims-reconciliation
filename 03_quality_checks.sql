-- Each of the first three queries should return no rows.
SELECT claim_reference, COUNT(*) AS occurrences FROM hospital_billing
GROUP BY claim_reference HAVING COUNT(*) > 1;

SELECT claim_reference, COUNT(*) AS occurrences FROM insurance_payments
GROUP BY claim_reference HAVING COUNT(*) > 1;

SELECT h.claim_reference, h.payer_name AS billing_payer, i.payer_name AS payment_payer
FROM hospital_billing h JOIN insurance_payments i ON h.claim_reference = i.claim_reference
WHERE h.payer_name <> i.payer_name;

-- Expect 13 billing rows, 13 payment rows and 17 joined references (9 both).
SELECT COUNT(*) AS joined_rows,
       COUNT(h.billing_id) AS billing_rows,
       COUNT(i.payment_id) AS payment_rows,
       COUNT(CASE WHEN h.billing_id IS NOT NULL AND i.payment_id IS NOT NULL THEN 1 END) AS matched
FROM hospital_billing h FULL OUTER JOIN insurance_payments i ON h.claim_reference = i.claim_reference;
