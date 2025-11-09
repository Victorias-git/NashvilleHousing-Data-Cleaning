SELECT * FROM nashvillehousing;

---POPULATE PROPERTY ADDRESS DATA
SELECT propertyaddress 
FROM nashvillehousing
WHERE propertyaddress IS NULL;

SELECT * 
FROM nashvillehousing
WHERE propertyaddress IS NULL;

SELECT * FROM nashvillehousing
ORDER BY parcelid;

SELECT a.parcelid, a.propertyaddress, b.parcelid, b.propertyaddress
FROM nashvillehousing a
JOIN nashvillehousing b
ON a.parcelid = b.parcelid
AND a.uniqueid <> b.uniqueid
WHERE a.propertyaddress IS NULL;

UPDATE nashvillehousing AS a
SET propertyaddress = COALESCE(a.propertyaddress, b.propertyaddress)
FROM nashvillehousing AS b
WHERE a.parcelid = b.parcelid
AND a.uniqueid <> b.uniqueid
AND a.propertyaddress IS NULL;


--- BREAKING OUT ADDRESS INTO INDIVIDUAL COLUMNS [ADDRESS, CITY, STATE]
SELECT propertyaddress 
FROM nashvillehousing;

SELECT
SUBSTRING(propertyaddress, 1, STRPOS(propertyaddress, ',') -1) as Address,
SUBSTRING(propertyaddress, STRPOS(propertyaddress, ',') +1, LENGTH(propertyaddress)) as Address
FROM nashvillehousing;

ALTER TABLE nashvillehousing
ADD propertysplitaddress VARCHAR(255);

Update nashvillehousing
SET propertysplitaddress = SUBSTRING(propertyaddress, 1, STRPOS(propertyaddress, ',') -1);

ALTER TABLE nashvillehousing
ADD propertysplitcity VARCHAR(255);

Update nashvillehousing
SET propertysplitcity = SUBSTRING(propertyaddress, STRPOS(propertyaddress, ',') +1, LENGTH(propertyaddress));

SELECT * 
FROM nashvillehousing;

--SPLITING OWNER ADDRESS USING SPLIT_PART
SELECT owneraddress
FROM nashvillehousing;

SELECT
	SPLIT_PART(owneraddress, ',', 1) AS OwnerStreetAddress,
	SPLIT_PART(owneraddress, ',', 2) AS OwnerCity,
	SPLIT_PART(owneraddress, ',', 3) AS OwnerState
FROM nashvillehousing;

ALTER TABLE nashvillehousing
ADD OwnerStreetAddress VARCHAR(255);

Update nashvillehousing
SET OwnerStreetAddress = SPLIT_PART(owneraddress, ',', 1)
	
ALTER TABLE nashvillehousing
ADD OwnerCity VARCHAR(255);

Update nashvillehousing
SET OwnerCity = SPLIT_PART(owneraddress, ',', 2)

ALTER TABLE nashvillehousing
ADD OwnerState VARCHAR(255);

Update nashvillehousing
SET OwnerState = SPLIT_PART(owneraddress, ',', 3)

---CHANGING Y AND N TO YES AND NO IN SOLDASVACANT FIELD
SELECT DISTINCT(soldasvacant), COUNT(soldasvacant)
FROM nashvillehousing
GROUP BY soldasvacant
ORDER BY 2;


Update nashvillehousing
SET soldasvacant =
	CASE
		WHEN soldasvacant = 'Y' THEN 'Yes'
		WHEN soldasvacant = 'N' THEN 'No'
		ELSE soldasvacant
	END
;

---REMOVE DUPLICATES
WITH RowNumCTE AS(
SELECT
	ROW_NUMBER() OVER (
	PARTITION BY parcelid, propertyaddress, saleprice, saledate, legalreference
				 ORDER BY uniqueid
	) AS row_num, *
FROM nashvillehousing
) 
DELETE FROM nashvillehousing AS n
USING RowNumCTE AS c
WHERE n.uniqueid = c.uniqueid
	AND c.row_num > 1
;

--CONFIRMING DUPLICATES DELETED
WITH RowNumCTE AS(
SELECT
	ROW_NUMBER() OVER (
	PARTITION BY parcelid, propertyaddress, saleprice, saledate, legalreference
				 ORDER BY uniqueid
	) AS row_num, *
FROM nashvillehousing
) 
SELECT *
FROM RowNumCTE
WHERE row_num > 1
ORDER BY propertyaddress
;


---DELETING UNSED COLUMNS
ALTER TABLE nashvillehousing
DROP COLUMN owneraddress,
DROP COLUMN taxdistrict,
DROP COLUMN propertyaddress;

SELECT *
FROM nashvillehousing;

---CONFIRMING IF WE COULD FILL THE OWNER ADDRESS
SELECT a.parcelid, a.ownerstreetaddress, a.ownercity, a.ownerstate, b.parcelid, b.ownerstreetaddress, b.ownercity, b.ownerstate
FROM nashvillehousing a
JOIN nashvillehousing b
ON a.parcelid = b.parcelid
AND a.uniqueid <> b.uniqueid
WHERE a.ownerstreetaddress IS NULL;