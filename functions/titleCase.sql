-- titleCase
-- Converts a string to Title Case, capitalizing the first letter of each word.
-- Handles delimiters: spaces, apostrophes, and periods.
-- Strips tabs, line feeds, and carriage returns before processing.
--
-- Usage:
--   SELECT titleCase('john o\'leary');       -- returns 'John O\'Leary'
--   SELECT titleCase('123 main st.');         -- returns '123 Main St.'
--   SELECT titleCase('ST. LOUIS, MO');        -- returns 'St. Louis, Mo'

DELIMITER $$
CREATE FUNCTION titleCase(str VARCHAR(500))
    RETURNS VARCHAR(500)
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE c VARCHAR(1);
    DECLARE result VARCHAR(500);

    -- Strip control characters and trim
    SET str = REPLACE(str, CHAR(9), '');
    SET str = REPLACE(str, CHAR(10), '');
    SET str = REPLACE(str, CHAR(13), '');
    SET str = RTRIM(LTRIM(LOWER(str)));

    SET result = str;

    -- Capitalize first character
    SET result = CONCAT(UPPER(SUBSTRING(result, 1, 1)), SUBSTRING(result, 2));

    -- Capitalize character after each space
    WHILE i <= LENGTH(result) DO
        SET c = SUBSTRING(result, i, 1);
        IF c = ' ' OR c = '\'' OR c = '.' THEN
            IF i < LENGTH(result) THEN
                SET result = CONCAT(
                    LEFT(result, i),
                    UPPER(SUBSTRING(result, i + 1, 1)),
                    SUBSTRING(result, i + 2)
                );
            END IF;
        END IF;
        SET i = i + 1;
    END WHILE;

    RETURN result;
END;
$$
DELIMITER ;
