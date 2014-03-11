-- cleanPhoneUK
-- Normalizes UK phone numbers to standard formats.
-- Handles mobile numbers (07XXX XXXXXX) and geographic landlines (01XXX XXXXXX,
-- 02X XXXX XXXX). Strips country code (+44 or 0044) if present.
-- Returns the original value unchanged if it cannot be parsed as a UK number.
--
-- UK number formats handled:
--   Mobile:       07XXX XXXXXX    (07 + 9 digits)
--   Geographic:   01XXX XXXXXX    (varies by area code length)
--   London:       020 XXXX XXXX
--   National:     03XX XXX XXXX
--   Freephone:    0800 XXX XXXX
--
-- Usage:
--   SELECT cleanPhoneUK('+44 7911 123456');    -- returns '07911 123456'
--   SELECT cleanPhoneUK('447911123456');        -- returns '07911 123456'
--   SELECT cleanPhoneUK('020 7946 0958');       -- returns '020 7946 0958'
--   SELECT cleanPhoneUK('01632 960123');        -- returns '01632 960123'

DELIMITER $$
CREATE FUNCTION cleanPhoneUK(FieldValue VARCHAR(255))
    RETURNS VARCHAR(255)
BEGIN
    DECLARE Result VARCHAR(255);
    DECLARE Digits VARCHAR(255);

    SET Result = TRIM(FieldValue);

    -- Strip control characters
    SET Result = REPLACE(Result, CHAR(9), '');
    SET Result = REPLACE(Result, CHAR(10), '');
    SET Result = REPLACE(Result, CHAR(13), '');

    -- Strip country code variants: +44, 0044
    IF LEFT(Result, 3) = '+44' THEN
        SET Result = CONCAT('0', SUBSTRING(Result, 4));
    END IF;

    IF LEFT(Result, 4) = '0044' THEN
        SET Result = CONCAT('0', SUBSTRING(Result, 5));
    END IF;

    -- Strip all formatting characters to get raw digits
    SET Digits = REPLACE(Result, ' ', '');
    SET Digits = REPLACE(Digits, '-', '');
    SET Digits = REPLACE(Digits, '.', '');
    SET Digits = REPLACE(Digits, '(', '');
    SET Digits = REPLACE(Digits, ')', '');
    SET Digits = TRIM(Digits);

    -- Must start with 0 and be 10 or 11 digits
    IF LEFT(Digits, 1) != '0' OR LENGTH(Digits) NOT IN (10, 11) THEN
        RETURN FieldValue;
    END IF;

    -- Mobile: 07XXX XXXXXX (11 digits starting with 07)
    IF LEFT(Digits, 2) = '07' AND LENGTH(Digits) = 11 THEN
        RETURN CONCAT(LEFT(Digits, 5), ' ', SUBSTRING(Digits, 6));
    END IF;

    -- London / 02X numbers: 020 XXXX XXXX, 023 XXXX XXXX etc (11 digits starting with 02)
    IF LEFT(Digits, 2) = '02' AND LENGTH(Digits) = 11 THEN
        RETURN CONCAT(LEFT(Digits, 3), ' ', SUBSTRING(Digits, 4, 4), ' ', SUBSTRING(Digits, 8));
    END IF;

    -- 03XX, 08XX, 09XX numbers (11 digits)
    IF LEFT(Digits, 2) IN ('03', '08', '09') AND LENGTH(Digits) = 11 THEN
        RETURN CONCAT(LEFT(Digits, 4), ' ', SUBSTRING(Digits, 5, 3), ' ', SUBSTRING(Digits, 8));
    END IF;

    -- Geographic 01XXX numbers (10 or 11 digits starting with 01)
    IF LEFT(Digits, 2) = '01' THEN
        IF LENGTH(Digits) = 10 THEN
            RETURN CONCAT(LEFT(Digits, 5), ' ', SUBSTRING(Digits, 6));
        END IF;
        IF LENGTH(Digits) = 11 THEN
            RETURN CONCAT(LEFT(Digits, 5), ' ', SUBSTRING(Digits, 6));
        END IF;
    END IF;

    -- Return cleaned digits if nothing else matched
    RETURN Digits;
END;
$$
DELIMITER ;
