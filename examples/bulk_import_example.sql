-- Example: Bulk import with normalization
-- This demonstrates a typical staging-table import pattern using
-- the mysql-data-utils functions.
--
-- Step 1: Create a staging table to hold raw imported data
CREATE TABLE IF NOT EXISTS staging_contacts (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    raw_name    VARCHAR(255),
    raw_phone   VARCHAR(255),
    raw_address VARCHAR(255),
    raw_city    VARCHAR(255),
    raw_state   VARCHAR(10),
    raw_zip     VARCHAR(20),
    raw_email   VARCHAR(255),
    imported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Step 2: Load your CSV data into the staging table
-- LOAD DATA INFILE '/path/to/import.csv'
-- INTO TABLE staging_contacts
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS
-- (raw_name, raw_phone, raw_address, raw_city, raw_state, raw_zip, raw_email);

-- Step 3: Review what came in before normalizing
SELECT
    raw_phone,
    cleanPhone(raw_phone) AS normalized_phone,
    raw_zip,
    cleanZip(raw_zip) AS normalized_zip,
    raw_email,
    validateEmail(raw_email) AS validated_email
FROM staging_contacts
LIMIT 20;

-- Step 4: Transfer to production table with normalization applied
INSERT INTO contacts (name, phone, address, city, state, zip, email)
SELECT
    titleCase(raw_name),
    cleanPhone(raw_phone),
    cleanAddress(raw_address),
    titleCase(raw_city),
    UPPER(TRIM(raw_state)),
    cleanZip(raw_zip),
    validateEmail(raw_email)
FROM staging_contacts;

-- Step 5: Check for records that failed validation
SELECT *
FROM contacts
WHERE zip IS NULL
   OR email IS NULL
ORDER BY id DESC;
