drop table if exists "nashvillehousing";
CREATE TABLE NashvilleHousing (
	UniqueID INT NOT NULL PRIMARY KEY,
	ParcelID VARCHAR(255),
	LandUse VARCHAR(50),
	PropertyAddress	VARCHAR(255),
	SaleDate DATE,
	SalePrice VARCHAR(50),
	LegalReference VARCHAR(50),
	SoldAsVacant VARCHAR(10),
	OwnerName VARCHAR(100),
	OwnerAddress VARCHAR(255),
	Acreage	DECIMAL(6,2),
	TaxDistrict VARCHAR(25),
	LandValue INT,
	BuildingValue INT,
	TotalValue INT,
	YearBuilt INT,
	Bedrooms INT,
	FullBath INT,
	HalfBath INT
);

copy "nashvillehousing"
FROM 'C:\PostgresData\nashvillehousing\Nashville Housing Data for Data Cleaning.csv'
DELIMITER ','
CSV HEADER
;

SELECT * FROM nashvillehousing;

