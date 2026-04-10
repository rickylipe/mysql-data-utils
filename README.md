# MySQL Data Utilitiess

A collection of MySQL stored functions for normalizing and cleaning common data types. Built for real ETL and data import work where source data arrives inconsistently formatted from spreadsheets, legacy databases, and third-party exports.

## Requirements

- MySQL 5.5+
- The `isNumeric` function must be installed before `cleanAddress` and `cleanZip`

## Functions

### Data Cleaning

| Function | Description |
|---|---|
| `isNumeric(str)` | Returns 1 if the string is a valid number, 0 otherwise |
| `cleanPhone(str)` | Normalizes US phone numbers to XXX-XXX-XXXX format |
| `cleanZip(str)` | Normalizes ZIP codes to 5-digit or ZIP+4 format |
| `cleanAddress(str)` | Expands and standardizes street address abbreviations |
| `validateEmail(str)` | Returns the email if valid, NULL otherwise |
| `titleCase(str)` | Converts a string to Title Case |

### International Phone Formatting

| Function | Description |
|---|---|
| `cleanPhoneUK(str)` | Normalizes UK phone numbers (mobile, geographic, London) |
| `cleanPhoneAU(str)` | Normalizes Australian phone numbers (mobile and landline by state) |

**Note on Canada:** Canadian numbers follow the same NANP format as US numbers (XXX-XXX-XXXX). The standard `cleanPhone` function handles them correctly - no separate function needed.

## Installation

Install in this order - `isNumeric` is a dependency for other functions:

```sql
-- Required first
SOURCE functions/isNumeric.sql;

-- Core functions
SOURCE functions/cleanPhone.sql;
SOURCE functions/cleanZip.sql;
SOURCE functions/cleanAddress.sql;
SOURCE functions/validateEmail.sql;
SOURCE functions/titleCase.sql;

-- International phone functions (optional)
SOURCE functions/cleanPhoneUK.sql;
SOURCE functions/cleanPhoneAU.sql;
```

## Usage Examples

### US Data Normalization

```sql
-- Normalize phone numbers during import
UPDATE contacts
SET phone = cleanPhone(phone)
WHERE phone IS NOT NULL;

-- Clean up ZIP codes from a spreadsheet import
UPDATE addresses
SET zip = cleanZip(zip)
WHERE zip IS NOT NULL;

-- Standardize a messy address field
SELECT cleanAddress('123 main st ne');
-- returns: '123 Main Street NE'

SELECT cleanPhone('(314) 555-1234 ext 99');
-- returns: '314-555-1234 x99'

SELECT cleanZip('631019234');
-- returns: '63101-9234'

SELECT validateEmail('user@example.com');
-- returns: 'user@example.com'

SELECT titleCase('john o\'leary');
-- returns: 'John O\'Leary'
```

### International Phone Formatting

```sql
-- UK mobile
SELECT cleanPhoneUK('+44 7911 123456');
-- returns: '07911 123456'

-- UK London landline
SELECT cleanPhoneUK('020 7946 0958');
-- returns: '020 7946 0958'

-- UK geographic
SELECT cleanPhoneUK('01632 960123');
-- returns: '01632 960123'

-- Australian mobile
SELECT cleanPhoneAU('+61 412 345 678');
-- returns: '0412 345 678'

-- Australian landline (NSW)
SELECT cleanPhoneAU('02 9876 5432');
-- returns: '(02) 9876 5432'

-- Australian landline (QLD)
SELECT cleanPhoneAU('07 3000 0000');
-- returns: '(07) 3000 0000'
```

## Real-World Use Case

These functions were built to handle data normalization during bulk imports from program management systems where address, phone, and ZIP data came from dozens of offices with no consistent formatting standards.

A typical import pipeline:

```sql
-- Load raw data into staging table first
LOAD DATA INFILE '/tmp/import.csv'
INTO TABLE staging_contacts
FIELDS TERMINATED BY ','
ENCLOSED BY '"\'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(raw_name, raw_phone, raw_address, raw_city, raw_state, raw_zip, raw_email);

-- Normalize during transfer to production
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

-- Check for records that failed validation
SELECT *
FROM contacts
WHERE zip IS NULL
   OR email IS NULL
ORDER BY id DESC;
```

## Notes

- `cleanAddress` is opinionated - it standardizes to full words (Street, not St). Adjust the replacements to match your style guide if needed.
- `cleanPhone` only formats 7 and 10 digit US numbers. Non-US numbers are returned unchanged.
- `cleanPhoneUK` handles the most common UK formats. Numbers that don't match a known pattern are returned with formatting stripped but otherwise unchanged.
- `cleanPhoneAU` handles mobile (04XX) and the four main area codes (02, 03, 07, 08). Non-standard numbers are returned with formatting stripped.
- All functions return the original value unchanged if they cannot parse it, except `validateEmail` and `cleanZip` which return NULL on invalid input.

## License

MIT
