# mysql-data-utils

A collection of MySQL stored functions for normalizing and cleaning common data types. Built for real ETL and data import work where source data arrives inconsistently formatted from spreadsheets, legacy databases, and third-party exports.

## Requirements

- MySQL 5.5+
- The `isNumeric` function must be installed before `cleanAddress` and `cleanZip`

## Functions

| Function | Description |
|---|---|
| `isNumeric(str)` | Returns 1 if the string is a valid number, 0 otherwise |
| `cleanPhone(str)` | Normalizes phone numbers to XXX-XXX-XXXX format |
| `cleanZip(str)` | Normalizes ZIP codes to 5-digit or ZIP+4 format |
| `cleanAddress(str)` | Expands and standardizes street address abbreviations |
| `validateEmail(str)` | Returns the email if valid, NULL otherwise |
| `titleCase(str)` | Converts a string to Title Case |

## Installation

Install in this order - `isNumeric` is a dependency for other functions:

```sql
SOURCE functions/isNumeric.sql;
SOURCE functions/cleanPhone.sql;
SOURCE functions/cleanZip.sql;
SOURCE functions/cleanAddress.sql;
SOURCE functions/validateEmail.sql;
SOURCE functions/titleCase.sql;
```

## Usage Examples

```sql
-- Normalize a phone number column during import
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

SELECT validateEmail('notvalid');
-- returns: NULL

SELECT titleCase('john o'leary');
-- returns: 'John O'Leary'
```

## Real-World Use Case

These functions were built to handle data normalization during bulk imports from agricultural program management systems where address, phone, and ZIP data came from dozens of county offices with no consistent formatting standards.

A typical import pipeline looked like this:

```sql
-- Load raw data into staging table first
LOAD DATA INFILE '/tmp/import.csv'
INTO TABLE staging_contacts
...

-- Normalize during transfer to production
INSERT INTO contacts (name, phone, address, zip, email)
SELECT
    titleCase(name),
    cleanPhone(phone),
    cleanAddress(address),
    cleanZip(zip),
    validateEmail(email)
FROM staging_contacts;
```

## Notes

- `cleanAddress` is opinionated - it standardizes to full words (Street, not St). Adjust the replacements to match your style guide if needed.
- `cleanPhone` only formats 7 and 10 digit numbers. International numbers are returned as-is.
- All functions return the original value unchanged if they cannot parse it, except `validateEmail` and `cleanZip` which return NULL on invalid input.

## License

MIT
