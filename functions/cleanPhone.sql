-- cleanPhone
-- Normalizes phone numbers to XXX-XXX-XXXX format.
-- Strips country codes, formatting characters, and handles extensions.
-- Returns the original value unchanged if it doesn't look like a phone number.
--
-- Usage:
--   SELECT cleanPhone('(314) 555-1234');    -- returns '314-555-1234'
--   SELECT cleanPhone('13145551234');        -- returns '314-555-1234'
--   SELECT cleanPhone('314.555.1234 x99');  -- returns '314-555-1234 x99'
--   SELECT cleanPhone('not a phone');        -- returns 'not a phone'

DELIMITER $$
CREATE FUNCTION cleanPhone(FieldValue VARCHAR(255))
    RETURNS VARCHAR(255)
BEGIN
    DECLARE Result VARCHAR(255);
    DECLARE Piece VARCHAR(255);

    SET Result = FieldValue;
    SET Piece = 'NONE';

    -- Strip control characters
    SET Result = REPLACE(Result, CHAR(9), '');
    SET Result = REPLACE(Result, CHAR(10), '');
    SET Result = REPLACE(Result, CHAR(13), '');

    -- Only process if it starts with a digit or opening paren
    IF ISNUMERIC(LEFT(LTRIM(Result), 1)) = 1 OR LEFT(LTRIM(Result), 1) = '(' THEN

        -- Strip leading country code with dash
        IF LEFT(Result, 2) = '1-' THEN
            SET Result = SUBSTRING(Result, 3, LENGTH(Result));
        END IF;

        -- Extract extension if present
        IF LOCATE('ext', Result) > 0 THEN
            SET Piece = TRIM(SUBSTRING(Result, LOCATE('ext', Result) + 3, LENGTH(Result)));
            SET Result = LEFT(Result, LOCATE('ext', Result) - 1);
        END IF;

        IF LOCATE('x', Result) > 0 THEN
            SET Piece = TRIM(SUBSTRING(Result, LOCATE('x', Result) + 1, LENGTH(Result)));
            SET Result = LEFT(Result, LOCATE('x', Result) - 1);
        END IF;

        -- Strip all formatting characters
        SET Result = REPLACE(Result, '-', '');
        SET Result = REPLACE(Result, ', ', '');
        SET Result = REPLACE(Result, '.', '');
        SET Result = REPLACE(Result, '(', '');
        SET Result = REPLACE(Result, ')', '');
        SET Result = REPLACE(Result, '[', '');
        SET Result = REPLACE(Result, ']', '');
        SET Result = REPLACE(Result, ' ', '');
        SET Result = TRIM(Result);

        -- Strip leading 1 (country code)
        IF LEFT(Result, 1) = '1' THEN
            SET Result = SUBSTRING(Result, 2, LENGTH(Result));
        END IF;

        IF LEFT(Result, 2) = '01' THEN
            SET Result = SUBSTRING(Result, 3, LENGTH(Result));
        END IF;

        -- Format based on length
        IF LENGTH(Result) = 7 THEN
            SET Result = CONCAT(LEFT(Result, 3), '-', RIGHT(Result, 4));
        END IF;

        IF LENGTH(Result) = 10 THEN
            SET Result = CONCAT(LEFT(Result, 3), '-', SUBSTRING(Result, 4, 3), '-', RIGHT(Result, 4));
        END IF;

        -- Re-append extension
        IF Piece <> 'NONE' THEN
            SET Result = CONCAT(Result, ' x', Piece);
        END IF;

    END IF;

    RETURN Result;
END;
$$
DELIMITER ;
