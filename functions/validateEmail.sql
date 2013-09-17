-- validateEmail
-- Returns the email address if it passes basic format validation, NULL otherwise.
-- Checks for presence of @ symbol, a domain, and a TLD.
-- This is intentionally a lightweight check - use application-level validation
-- for anything security-critical.
--
-- Usage:
--   SELECT validateEmail('user@example.com');   -- returns 'user@example.com'
--   SELECT validateEmail('notanemail');           -- returns NULL
--   SELECT validateEmail('missing@tld');          -- returns NULL

DELIMITER $$
CREATE FUNCTION validateEmail(FieldValue VARCHAR(255))
    RETURNS VARCHAR(255)
BEGIN
    DECLARE Result VARCHAR(255);

    SET Result = TRIM(FieldValue);

    IF Result IS NOT NULL
        AND LENGTH(Result) > 5
        AND Result REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$'
    THEN
        RETURN LOWER(Result);
    ELSE
        RETURN NULL;
    END IF;
END;
$$
DELIMITER ;
