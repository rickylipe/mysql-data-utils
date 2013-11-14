-- cleanAddress
-- Normalizes street addresses by expanding common abbreviations to full words.
-- Handles street types (St, Ave, Blvd, etc), directionals (N, S, NE, etc),
-- rural routes, PO boxes, and ordinal stripping (1st -> 1).
-- Requires isNumeric to be installed.
--
-- Usage:
--   SELECT cleanAddress('123 main st');           -- returns '123 Main Street'
--   SELECT cleanAddress('456 oak ave ne');        -- returns '456 Oak Avenue NE'
--   SELECT cleanAddress('rr2 box 45');            -- returns 'Rural Route 2 Box 45'

DELIMITER $$
CREATE FUNCTION cleanAddress( FieldValue VARCHAR(255) )
	RETURNS VARCHAR(255)
BEGIN
	DECLARE Result VARCHAR(255);
	DECLARE Piece VARCHAR(255);

	SET Result = LOWER(FieldValue);

	SET Result = REPLACE(Result, CHAR(9), ''); 
	SET Result = REPLACE(Result, CHAR(10), ''); 
	SET Result = REPLACE(Result, CHAR(13), '');
	
	IF LOCATE('.', Result) > 0 AND LOCATE('. ', Result) = 0 THEN
		SET Result = REPLACE(Result, '.', '. ');
	END IF;

	IF (LEFT(Result, 1) IN ('_', ']', '!', '/')) THEN
		SET Result = SUBSTRING(Result, 2, LENGTH(Result));
	END IF;

	IF (LOCATE('. rd.', Result) > 0) THEN
		SET Result = REPLACE(Result, '. rd.', ' Road');
	END IF;

	IF (LOCATE(' rd.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' rd.', ' Road');
	END IF;

	IF (LOCATE(' rd', Result) > 0) THEN
		SET Result = REPLACE(Result, ' rd', ' Road');
	END IF;

	IF (LOCATE(' ro. ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ro. ', ' Road');
	END IF;

	IF (LOCATE(' ro ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ro ', ' Road');
	END IF;

	IF (RIGHT(Result, 4) = '. rd') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Road'); 
	END IF;

	IF (LOCATE(' road', Result) > 0) THEN
		SET Result = REPLACE(Result, ' road', ' Road');
	END IF;

	IF (LOCATE(' st. route', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. route', ' State Route');
	END IF;

	IF (LOCATE(' st. rte.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. rte.', ' State Route');
	END IF;

	IF (LOCATE(' st. rt.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. rt.', ' State Route');
	END IF;

	IF (LOCATE(' st rt.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st rt.', ' State Route');
	END IF;

	IF (LOCATE(' st. rte', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. rte', ' State Route');
	END IF;

	IF (LOCATE(' st. rt', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. rt', ' State Route');
	END IF;

	IF (LOCATE(' st route', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st route', ' State Route');
	END IF;

	IF (LOCATE(' st rte', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st rte', ' State Route');
	END IF;

	IF (LOCATE(' st rt', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st rt', ' State Route');
	END IF;

	IF (LOCATE('s. r.', Result) > 0) THEN
		SET Result = REPLACE(Result, 's. r.', 'State Route');
	END IF;

	IF (LOCATE(' sr ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' sr ', ' State Route ');
	END IF;

	IF (LOCATE(' state route', Result) > 0) THEN
		SET Result = REPLACE(Result, ' state route', ' State Route');
	END IF;

	IF (LOCATE(' rte.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' rte.', ' Route');
	END IF;

	IF (LOCATE(' rt.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' rt.', ' Route');
	END IF;

	IF (LOCATE(' rte', Result) > 0) THEN
		SET Result = REPLACE(Result, ' rte', ' Route');
	END IF;

	IF (LOCATE(' rt', Result) > 0) THEN
		SET Result = REPLACE(Result, ' rt', ' Route');
	END IF;

	IF (LOCATE(' route', Result) > 0) THEN
		SET Result = REPLACE(Result, ' route', ' Route');
	END IF;

	IF (LOCATE(' co.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' co.', ' County');
	END IF;

	IF (LOCATE(' co ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' co ', ' County ');
	END IF;

	IF (LOCATE(' cty.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cty.', ' County');
	END IF;

	IF (LOCATE(' cty ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cty ', ' County ');
	END IF;

	IF (LOCATE(' cnty.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cnty.', ' County');
	END IF;

	IF (LOCATE(' cnty ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cnty ', ' County ');
	END IF;

	IF (LOCATE(' county', Result) > 0) THEN
		SET Result = REPLACE(Result, ' county', ' County');
	END IF;

	IF (LOCATE(' st. hwy.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. hwy.', ' State Highway');
	END IF;

	IF (LOCATE(' st hwy.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st hwy.', ' State Highway');
	END IF;

	IF (LOCATE(' st. hwy', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st. hwy', ' State Highway');
	END IF;

	IF (LOCATE(' st hwy', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st hwy', ' State Highway');
	END IF;

	IF (LOCATE(' state highway', Result) > 0) THEN
		SET Result = REPLACE(Result, ' state highway', ' State Highway');
	END IF;

	IF (LOCATE(' hwy.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' hwy.', ' Highway');
	END IF;

	IF (LOCATE(' highwy', Result) > 0) THEN
		SET Result = REPLACE(Result, ' highwy', ' Highway');
	END IF;

	IF (LOCATE(' hiway', Result) > 0) THEN
		SET Result = REPLACE(Result, ' hiway', ' Highway');
	END IF;

	IF (LOCATE(' hwy', Result) > 0) THEN
		SET Result = REPLACE(Result, ' hwy', ' Highway');
	END IF;

	IF (LOCATE(' highway', Result) > 0) THEN
		SET Result = REPLACE(Result, ' highway', ' Highway');
	END IF;

	IF (LOCATE(' tnship.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' tnship.', ' Township');
	END IF;

	IF (LOCATE(' tnship', Result) > 0) THEN
		SET Result = REPLACE(Result, ' tnship', ' Township');
	END IF;

	IF (LOCATE(' twnshp.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' twnshp.', ' Township');
	END IF;

	IF (LOCATE(' twnshp', Result) > 0) THEN
		SET Result = REPLACE(Result, ' twnshp', ' Township');
	END IF;

	IF (LOCATE(' tnshp.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' tnshp.', ' Township');
	END IF;

	IF (LOCATE(' tnshp', Result) > 0) THEN
		SET Result = REPLACE(Result, ' tnshp', ' Township');
	END IF;

	IF (LOCATE(' twp.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' twp.', ' Township');
	END IF;

	IF (LOCATE(' twp', Result) > 0) THEN
		SET Result = REPLACE(Result, ' twp', ' Township');
	END IF;

	IF (LOCATE(' township', Result) > 0) THEN
		SET Result = REPLACE(Result, ' township', ' Township');
	END IF;

	IF (LOCATE('pkwy.', Result) > 0) THEN
		SET Result = REPLACE(Result, 'pkwy.', 'Parkway');
	END IF;

	IF (LOCATE('pkwy', Result) > 0) THEN
		SET Result = REPLACE(Result, 'pkwy', 'Parkway');
	END IF;

	IF (LOCATE(' parkway', Result) > 0) THEN
		SET Result = REPLACE(Result, ' parkway', 'Parkway');
	END IF;

	IF (LOCATE('. ave.', Result) > 0) THEN
		SET Result = REPLACE(Result, '. ave.', ' Avenue');
	END IF;

	IF (LOCATE(' ave.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ave.', ' Avenue');
	END IF;

	IF (LOCATE(' av.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' av.', ' Avenue');
	END IF;

	IF (LOCATE(' ave ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ave ', ' Avenue ');
	END IF;

	IF (LOCATE(' avee ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' avee ', ' Avenue E ');
	END IF;

	IF (LOCATE(' av ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' av ', ' Avenue ');
	END IF;

	IF (RIGHT(Result, 5) = ' avee') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 5), ' Avenue E');
	END IF;

	IF (RIGHT(Result, 4) = ' ave') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 4), ' Avenue');
	END IF;

	IF (RIGHT(Result, 3) = ' av') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Avenue');
	END IF;

	IF (LOCATE(' avenue', Result) > 0) THEN
		SET Result = REPLACE(Result, ' avenue', ' Avenue');
	END IF;

	IF (LOCATE('. st.', Result) > 0) THEN
		SET Result = REPLACE(Result, '. st.', ' Street');
	END IF;

	IF (LOCATE(' str ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' str ', ' Street ');
	END IF;

	IF (LOCATE(' str.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' str.', ' Street');
	END IF;

	IF (LOCATE(' st.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st.', ' Street');
	END IF;

	IF (LOCATE(' st, ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st, ', ' Street');
	END IF;

	IF (LOCATE(' st, ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st, ', ' Street');
	END IF;

	IF (LOCATE(' sr.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' sr.', ' Street');
	END IF;

	IF (LOCATE(' st ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' st ', ' Street ');
	END IF;

	IF (RIGHT(Result, 3) = ' st') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Street');
	END IF;

	IF (RIGHT(Result, 4) = ' str') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 4), ' Street');
	END IF;

	IF (LOCATE(' street', Result) > 0) THEN
		SET Result = REPLACE(Result, ' street', ' Street');
	END IF;

	IF (LOCATE(' ct.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ct.', ' Court');
	END IF;

	IF (LOCATE(' ct ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ct ', ' Court ');
	END IF;

	IF (RIGHT(Result, 3) = ' ct') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Court');
	END IF;

	IF (LOCATE(' court', Result) > 0) THEN
		SET Result = REPLACE(Result, ' court', ' Court');
	END IF;

	IF (LOCATE(' ln.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ln.', ' Lane');
	END IF;

	IF (LOCATE(' ln ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ln ', ' Lane ');
	END IF;

	IF (RIGHT(Result, 3) = ' ln') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Lane');
	END IF;

	IF (LOCATE(' lane', Result) > 0) THEN
		SET Result = REPLACE(Result, ' lane', ' Lane');
	END IF;

	IF (LOCATE(' dr.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' dr.', ' Drive');
	END IF;

	IF (LOCATE(' dr ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' dr ', ' Drive ');
	END IF;

	IF (RIGHT(Result, 3) = ' dr') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Drive');
	END IF;

	IF (LOCATE(' drive', Result) > 0) THEN
		SET Result = REPLACE(Result, ' drive', ' Drive');
	END IF;

	IF (LOCATE(' pl.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' pl.', ' Place');
	END IF;

	IF (LOCATE(' pl ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' pl ', ' Place ');
	END IF;

	IF (RIGHT(Result, 3) = ' pl') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' Place');
	END IF;

	IF (LOCATE(' place', Result) > 0) THEN
		SET Result = REPLACE(Result, ' place', ' Place');
	END IF;

	IF (LOCATE(' blvd.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' blvd.', ' Boulevard');
	END IF;

	IF (LOCATE(' blvd', Result) > 0) THEN
		SET Result = REPLACE(Result, ' blvd', ' Boulevard ');
	END IF;

	IF (LOCATE(' boulevard', Result) > 0) THEN
		SET Result = REPLACE(Result, ' boulevard', ' Boulevard');
	END IF;

	IF (LOCATE(' trl.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' trl.', ' Trail');
	END IF;

	IF (LOCATE(' trl ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' trl ', ' Trail ');
	END IF;

	IF (RIGHT(Result, 4) = ' trl') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 4), ' Trail');
	END IF;

	IF (LOCATE(' trail', Result) > 0) THEN
		SET Result = REPLACE(Result, ' trail', ' Trail');
	END IF;

	IF (LOCATE(' cir.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cir.', ' Circle');
	END IF;

	IF (LOCATE(' cir ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cir ', ' Circle ');
	END IF;

	IF (RIGHT(Result, 4) = ' cir') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 4), ' Circle');
	END IF;

	IF (LOCATE('dove cr.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cr.', ' Circle');
	END IF;

	IF (LOCATE(' circle', Result) > 0) THEN
		SET Result = REPLACE(Result, ' circle', ' Circle');
	END IF;

	IF (LOCATE(' cr.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' cr.', ' County Road');
	END IF;

	IF (LOCATE(' c. r.', Result) > 0) THEN
		SET Result = REPLACE(Result, ' c. r.', ' County Road');
	END IF;

	IF (LOCATE('cr ', Result) > 0) THEN
		SET Result = REPLACE(Result, 'cr ', ' County Road ');
	END IF;

	IF (RIGHT(Result, 3) = ' cr') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' County Road');
	END IF;

	IF (LOCATE(' county road', Result) > 0) THEN
		SET Result = REPLACE(Result, ' county road', ' County Road');
	END IF;

	IF (LOCATE('po ', Result) > 0) THEN
		SET Result = REPLACE(Result, 'po ', 'PO ');
	END IF;

	IF (LOCATE('p. o.', Result) > 0) THEN
		SET Result = REPLACE(Result, 'p. o.', 'PO');
	END IF;

	IF (LOCATE('p o ', Result) > 0) THEN
		SET Result = REPLACE(Result, 'p o ', 'PO ');
	END IF;

	IF (LOCATE(' box ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' box ', ' Box ');
	END IF;

	IF (LOCATE('box ', Result) > 0) THEN
		SET Result = REPLACE(Result, 'box ', 'Box ');
	END IF;

	IF (LOCATE('rr1', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr1', 'RR 1');
	END IF;

	IF (LOCATE('rr2', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr2', 'RR 2');
	END IF;

	IF (LOCATE('rr3', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr3', 'RR 3');
	END IF;

	IF (LOCATE('rr4', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr4', 'RR 4');
	END IF;

	IF (LOCATE('rr5', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr5', 'RR 5');
	END IF;

	IF (LOCATE('rr6', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr6', 'RR 6');
	END IF;

	IF (LOCATE('rr7', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr7', 'RR 7');
	END IF;

	IF (LOCATE('rr8', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr8', 'RR 8');
	END IF;

	IF (LOCATE('rr9', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr9', 'RR 9');
	END IF;

	IF (LOCATE('rr#1', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#1', 'RR 1');
	END IF;

	IF (LOCATE('rr#2', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#2', 'RR 2');
	END IF;

	IF (LOCATE('rr#3', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#3', 'RR 3');
	END IF;

	IF (LOCATE('rr#4', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#4', 'RR 4');
	END IF;
	
	IF (LOCATE('rr#5', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#5', 'RR 5');
	END IF;

	IF (LOCATE('rr#6', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#6', 'RR 6');
	END IF;

	IF (LOCATE('rr#7', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#7', 'RR 7');
	END IF;

	IF (LOCATE('rr#8', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#8', 'RR 8');
	END IF;

	IF (LOCATE('rr#9', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr#9', 'RR 9');
	END IF;

	IF (LOCATE('rr ', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr ', 'Rural Route ');
	END IF;

	IF (LOCATE('rr', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rr', 'Rural Route');
	END IF;

	IF (LOCATE('rural route', Result) > 0) THEN
		SET Result = REPLACE(Result, 'rural route', 'Rural Route');
	END IF;

	IF (LOCATE(' us ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' us ', ' US ');
	END IF;

	IF (LOCATE(' u. s. ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' u. s. ', ' US ');
	END IF;

	IF (LOCATE(' no. ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' no. ', ' N ');
	END IF;

	IF (LOCATE(' no ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' no ', ' N ');
	END IF;

	IF (LOCATE(' so. ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' so. ', ' S ');
	END IF;

	IF (LOCATE(' so ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' so ', ' S ');
	END IF;

	IF (LOCATE(' ne ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' ne ', ' NE ');
	END IF;

	IF (LOCATE('n. e.', Result) > 0) THEN
		SET Result = REPLACE(Result, 'n. e.', 'NE');
	END IF;

	IF (LOCATE(' n e ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' n e ', ' NE ');
	END IF;

	IF (RIGHT(Result, 3) = ' ne') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' NE');
	END IF;

	IF (LOCATE(' nw ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' nw ', ' NW ');
	END IF;

	IF (LOCATE('n. w.', Result) > 0) THEN
		SET Result = REPLACE(Result, 'n. w.', 'NW');
	END IF;

	IF (LOCATE(' n w ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' n w ', ' NW ');
	END IF;

	IF (RIGHT(Result, 3) = ' nw') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' NW');
	END IF;

	IF (LOCATE(' se ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' se ', ' SE ');
	END IF;

	IF (LOCATE('s. e.', Result) > 0) THEN
		SET Result = REPLACE(Result, 's. e.', 'SE');
	END IF;

	IF (LOCATE(' s e ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' s e ', ' SE ');
	END IF;

	IF (RIGHT(Result, 3) = ' se') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' SE');
	END IF;

	IF (LOCATE(' sw ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' sw ', ' SW ');
	END IF;

	IF (LOCATE('s. w.', Result) > 0) THEN
		SET Result = REPLACE(Result, 's. w.', 'SW');
	END IF;

	IF (LOCATE(' s w ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' s w ', ' SW ');
	END IF;

	IF (RIGHT(Result, 3) = ' sw') THEN
		SET Result = CONCAT(LEFT(Result, LENGTH(Result) - 3), ' SW');
	END IF;

	IF (LOCATE(' lk. ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' lk. ', ' Lake ');
	END IF;

	IF (LOCATE(' lk ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' lk ', ' Lake ');
	END IF;

	IF (LOCATE(' lake ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' lake ', ' Lake ');
	END IF;

	IF (LOCATE('. ', Result) > 0) THEN
		SET Result = REPLACE(Result, '. ', ' ');
	END IF;

	IF (LOCATE('.', Result) > 0) THEN
		SET Result = REPLACE(Result, '.', ' ');
	END IF;

	IF (LOCATE(' th ', Result) > 0) THEN
		SET Result = REPLACE(Result, ' th ', ' ');
	END IF;

	SET Result = REPLACE(Result, '`', '');
	SET Result = REPLACE(Result, '  ', ' ');
	SET Result = REPLACE(Result, '  ', ' ');

	IF (LOCATE('1st', Result) > 0) THEN
		SET Result = REPLACE(Result, '1st', '1');
	END IF;

	IF (LOCATE('1th', Result) > 0) THEN
		SET Result = REPLACE(Result, '1th', '1');
	END IF;

	IF (LOCATE('2nd', Result) > 0) THEN
		SET Result = REPLACE(Result, '2nd', '2');
	END IF;

	IF (LOCATE('2th', Result) > 0) THEN
		SET Result = REPLACE(Result, '2th', '2');
	END IF;

	IF (LOCATE('3rd', Result) > 0) THEN
		SET Result = REPLACE(Result, '3rd', '3');
	END IF;

	IF (LOCATE('3th', Result) > 0) THEN
		SET Result = REPLACE(Result, '3th', '3');
	END IF;

	IF (LOCATE('4th', Result) > 0) THEN
		SET Result = REPLACE(Result, '4th', '4');
	END IF;

	IF (LOCATE('5th', Result) > 0) THEN
		SET Result = REPLACE(Result, '5th', '5');
	END IF;

	IF (LOCATE('6th', Result) > 0) THEN
		SET Result = REPLACE(Result, '6th', '6');
	END IF;

	IF (LOCATE('7th', Result) > 0) THEN
		SET Result = REPLACE(Result, '7th', '7');
	END IF;

	IF (LOCATE('8th', Result) > 0) THEN
		SET Result = REPLACE(Result, '8th', '8');
	END IF;

	IF (LOCATE('9th', Result) > 0) THEN
		SET Result = REPLACE(Result, '9th', '9');
	END IF;

	IF (LOCATE('0th', Result) > 0) THEN
		SET Result = REPLACE(Result, '0th', '0');
	END IF;

	SET Result = REPLACE(Result, ' a', ' A');
	SET Result = REPLACE(Result, ' b', ' B');
	SET Result = REPLACE(Result, ' c', ' C');
	SET Result = REPLACE(Result, ' d', ' D');
	SET Result = REPLACE(Result, ' e', ' E');
	SET Result = REPLACE(Result, ' f', ' F');
	SET Result = REPLACE(Result, ' g', ' G');
	SET Result = REPLACE(Result, ' h', ' H');
	SET Result = REPLACE(Result, ' i', ' I');
	SET Result = REPLACE(Result, ' j', ' J');
	SET Result = REPLACE(Result, ' k', ' K');
	SET Result = REPLACE(Result, ' L', ' L');
	SET Result = REPLACE(Result, ' m', ' M');
	SET Result = REPLACE(Result, ' n', ' N');
	SET Result = REPLACE(Result, ' o', ' O');
	SET Result = REPLACE(Result, ' p', ' P');
	SET Result = REPLACE(Result, ' q', ' Q');
	SET Result = REPLACE(Result, ' r', ' R');
	SET Result = REPLACE(Result, ' s', ' S');
	SET Result = REPLACE(Result, ' t', ' T');
	SET Result = REPLACE(Result, ' u', ' U');
	SET Result = REPLACE(Result, ' v', ' V');
	SET Result = REPLACE(Result, ' w', ' W');
	SET Result = REPLACE(Result, ' x', ' X');
	SET Result = REPLACE(Result, ' y', ' Y');
	SET Result = REPLACE(Result, ' z', ' Z');
	SET Result = TRIM(Result);

	IF (LENGTH(Result) > 1) THEN
		SET Result = UPPER(CONCAT(LEFT(Result, 1), RIGHT(Result, LENGTH(Result) - 1)));
	END IF;

	IF (ISNUMERIC(LEFT(Result, LOCATE(' ', Result))) = 1 AND ISNUMERIC(LEFT(SUBSTRING(Result, LOCATE(' ', Result) + 1, LENGTH(Result)), LOCATE(' ', SUBSTRING(Result, LOCATE(' ', Result) + 1, LENGTH(Result))))) = 1 AND LOCATE('-', Result) = 0) THEN
		SET Result = CONCAT(LEFT(Result, LOCATE(' ', Result)), '-', SUBSTRING(Result, LOCATE(' ', Result), LENGTH(Result)));
	END IF;

	IF (ISNUMERIC(LEFT(Result, LOCATE(' ', Result))) = 1 AND ISNUMERIC(SUBSTRING(Result, LOCATE(' ', Result) + 1, LENGTH(Result))) = 1 AND LOCATE('-', Result) = 0) THEN
		SET Result = CONCAT(LEFT(Result, LOCATE(' ', Result)), '-', SUBSTRING(Result, LOCATE(' ', Result), LENGTH(Result)));
	END IF;

	RETURN Result;
END;
$$ 
DELIMITER ;