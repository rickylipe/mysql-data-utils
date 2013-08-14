-- isNumeric
-- Returns 1 if the input string is a valid numeric value, 0 otherwise.
-- Required by cleanZip and cleanAddress.
--
-- Usage:
--   SELECT isNumeric('12345');   -- returns 1
--   SELECT isNumeric('abc');     -- returns 0
--   SELECT isNumeric('3.14');    -- returns 1

CREATE FUNCTION isNumeric(sIn VARCHAR(1024))
    RETURNS TINYINT(4)
    RETURN sIn REGEXP '^(-|\\+){0,1}([0-9]+\\.[0-9]*|[0-9]*\\.[0-9]+|[0-9]+)$';
