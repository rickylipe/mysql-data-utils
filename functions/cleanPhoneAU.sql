-- cleanPhoneAU
-- Normalizes Australian phone numbers to standard formats.
-- Handles mobile numbers (04XX XXX XXX) and landlines by state area code.
-- Strips country code (+61 or 0061) if present.
-- Returns the original value unchanged if it cannot be parsed as an AU number.
--
-- Australian number formats:
--   Mobile:     04XX XXX XXX    (starts with 04, 10 digits)
--   NSW/ACT:    (02) XXXX XXXX
--   VIC/TAS:    (03) XXXX XXXX
--   QLD:        (07) XXXX XXXX
--   SA/WA/NT:   (08) XXXX XXXX
--
-- Usage:
--   SELECT cleanPhoneAU('+61 412 345 678');    -- returns '0412 345 678'
--   SELECT cleanPhoneAU('0412345678');          -- returns '0412 345 678'
--   SELECT cleanPhoneAU('02 9876 5432');        -- returns '(02) 9876 5432'
--   SELECT cleanPhoneAU('61 7 3000 0000');      -- returns '(07) 3000 0000'

DELIMITER $$
CREATE FUNCTION cleanPhoneAU(FieldValue VARCHAR(255))
    RETURNS VARCHAR(255)
BEGIN
    DECLARE Result VARCHAR(255);
    DECLARE Digits VARCHAR(255);

    SET Result = TRIM(FieldValue);

    -- Strip control characters
    SET Result = REPLACE(Result, CHAR(9), '');
    SET Result = REPLACE(Result, CHAR(10), '');
    SET Result = REPLACE(Result, CHAR(13), '');

    -- Strip country code variants: +61, 0061, 61
    IF LEFT(Result, 3) = '+61' THEN
        SET Result = CONCAT('0', TRIM(SUBSTRING(Result, 4)));
    END IF;

    IF LEFT(Result, 4) = '0061' THEN
        SET Result = CONCAT('0', SUBSTRING(Result, 5));
    END IF;

    -- Handle bare country code (61 followed by area code, no leading 0)
    IF LEFT(Result, 2) = '61' AND LENGTH(REPLACE(REPLACE(REPLACE(Result, ' ', ''), '-', ''), '.', '')) = 11 THEN
        SET Result = CONCAT('0', SUBSTRING(Result, 3));
    END IF;

    -- Strip all formatting to raw digits
    SET Digits = REPLACE(Result, ' ', '');
    SET Digits = REPLACE(Digits, '-', '');
    SET Digits = REPLACE(Digits, '.', '');
    SET Digits = REPLACE(Digits, '(', '');
    SET Digits = REPLACE(Digits, ')', '');
    SET Digits = TRIM(Digits);

    -- Must start with 0 and be 10 digits
    IF LEFT(Digits, 1) != '0' OR LENGTH(Digits) != 10 THEN
        RETURN FieldValue;
    END IF;

    -- Mobile: 04XX XXX XXX
    IF LEFT(Digits, 2) = '04' THEN
        RETURN CONCAT(LEFT(Digits, 4), ' ', SUBSTRING(Digits, 5, 3), ' ', SUBSTRING(Digits, 8));
    END IF;

    -- Landline: (0X) XXXX XXXX
    IF LEFT(Digits, 1) = '0' AND LEFT(Digits, 2) IN ('02', '03', '07', '08') THEN
        RETURN CONCAT('(', LEFT(Digits, 2), ') ', SUBSTRING(Digits, 3, 4), ' ', SUBSTRING(Digits, 7));
    END IF;

    -- Return cleaned digits if nothing matched
    RETURN Digits;
END;
$$
DELIMITER ;
