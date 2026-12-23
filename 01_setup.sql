-- Run in a new empty database or schema. All records are synthetic.
CREATE TABLE hospital_billing (
    billing_id INTEGER PRIMARY KEY,
    claim_reference VARCHAR(20) NOT NULL UNIQUE,
    payer_name VARCHAR(100) NOT NULL,
    expected_amount NUMERIC(12,2) CHECK (expected_amount >= 0)
);
INSERT INTO hospital_billing VALUES
    (201, 'CLM001', 'Northstar Health', 1500),
    (202, 'CLM002', 'Northstar Health', 3500),
    (203, 'CLM003', 'Northstar Health', 1800),
    (204, 'CLM004', 'Northstar Health', 1200),
    (205, 'CLM005', 'Meridian Benefits', 6000),
    (206, 'CLM006', 'Meridian Benefits', NULL),
    (207, 'CLM007', 'Meridian Benefits', 2200),
    (208, 'CLM008', 'Meridian Benefits', 1000),
    (209, 'CLM009', 'Summit Care', 500),
    (210, 'CLM010', 'Summit Care', NULL),
    (211, 'CLM011', 'Summit Care', 3000),
    (212, 'CLM012', 'Harbor Mutual', 4000),
    (213, 'CLM013', 'Harbor Mutual', NULL);

CREATE TABLE insurance_payments (
    payment_id INTEGER PRIMARY KEY,
    claim_reference VARCHAR(20) NOT NULL UNIQUE,
    payer_name VARCHAR(100) NOT NULL,
    paid_amount NUMERIC(12,2) CHECK (paid_amount >= 0)
);
INSERT INTO insurance_payments VALUES
    (501, 'CLM001', 'Northstar Health', 1500),
    (502, 'CLM002', 'Northstar Health', 2700),
    (503, 'CLM003', 'Northstar Health', 1950),
    (504, 'CLM014', 'Northstar Health', 600),
    (505, 'CLM005', 'Meridian Benefits', 6800),
    (506, 'CLM006', 'Meridian Benefits', 600),
    (507, 'CLM007', 'Meridian Benefits', NULL),
    (508, 'CLM008', 'Meridian Benefits', 1000),
    (509, 'CLM009', 'Summit Care', 500),
    (510, 'CLM010', 'Summit Care', NULL),
    (511, 'CLM015', 'Summit Care', 900),
    (512, 'CLM016', 'Prairie Shield', 2500),
    (513, 'CLM017', 'Prairie Shield', NULL);
