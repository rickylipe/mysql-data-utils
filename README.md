# mysql-data-utils

A collection of MySQL stored functions for normalizing and cleaning common data types - phone numbers, addresses, ZIP codes, email addresses, and more.

These were built for real data import and ETL work where source data comes in inconsistently formatted from spreadsheets, legacy systems, and third-party exports.

## Requirements

- MySQL 5.5+
- Functions must be installed in the order listed under Dependencies

## Functions

| Function | Description |
|---|---|
| `isNumeric(str)` | Returns 1 if the string is numeric, 0 if not |
| `cleanPhone(str)` | Normalizes phone numbers to XXX-XXX-XXXX format |
| `cleanZip(str)` | Normalizes ZIP codes to 5 or 9-digit format |
| `cleanAddress(str)` | Expands and standardizes street address abbreviations |
| `validateEmail(str)` | Returns the email if valid, NULL if not |
| `titleCase(str)` | Converts a string to Title Case |

## Installation

Install functions in this order - some depend on others:

```sql
-- 1. Install dependencies first
SOURCE functions/isNumeric.sql;

-- 2. Install remaining functions in any order
SOURCE functions/cleanPhone.sql;
SOURCE functions/cleanZip.sql;
SOURCE functions/cleanAddress.sql;
SOURCE functions/validateEmail.sql;
SOURCE functions/titleCase.sql;
```

## License

MIT
