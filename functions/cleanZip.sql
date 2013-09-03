-- cleanZip
-- Normalizes ZIP codes to standard 5-digit or ZIP+4 (XXXXX-XXXX) format.
-- Returns NULL if the value cannot be parsed as a valid ZIP code.
-- Requires isNumeric to be installed.
--
-- Usage:
--   SELECT cleanZip('63101');        -- returns '63101'
--   SELECT cleanZip('631019234');    -- returns '63101-9234'
--   SELECT cleanZip('63101-9234');   -- returns '63101-9234'
--   SELECT cleanZip('not a zip');    -- returns NULL

DELIMITER $$
CREATE FUNCTION cleanZip(FieldValue VARCHAR(255))
    RETURNS VARCHAR(10)
BEGIN
    DECLARE ZipWhole VARCHAR(255);
    DECLARE ZipPiece VARCHAR(255);
    DECLARE FinalZip VARCHAR(255);

    SET ZipWhole = TRIM(FieldValue);
    SET ZipPiece = 'NONE';

    IF (ZipWhole IS NOT NULL)
        AND (LENGTH(ZipWhole) > 4)
        AND (isNumeric(LEFT(ZipWhole, 5)) = 1)
    THEN
        -- Strip everything except digits
        SET ZipWhole = TRIM(REGEXP_REPLACE(ZipWhole, '[^0-9]', ''));

        IF LENGTH(ZipWhole) = 5 THEN
            SET FinalZip = ZipWhole;
        ELSEIF LENGTH(ZipWhole) = 9 THEN
            SET FinalZip = CONCAT(LEFT(ZipWhole, 5), '-', RIGHT(ZipWhole, 4));
        ELSE
            SET FinalZip = LEFT(ZipWhole, 5);
        END IF;

    ELSE
        SET FinalZip = NULL;
    END IF;

    RETURN FinalZip;
END;
$$
DELIMITER ;
