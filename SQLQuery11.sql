USE ConferenceDWH;
CREATE TABLE dbo.FactYearlyStats (
    Year INT,
    ConferenceCount INT
);


CREATE TABLE dbo.DimDate (
    DateKey INT PRIMARY KEY,        -- Формат YYYYMMDD (напр. 20250105)
    FullDate DATE,
    Year INT,
    Month INT,
    MonthName NVARCHAR(20)
);
GO

-- Заповнюємо даними (цикл)
DECLARE @StartDate DATE = '2020-01-01';
DECLARE @EndDate DATE = '2030-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO dbo.DimDate (DateKey, FullDate, Year, Month, MonthName)
    VALUES (
        CAST(CONVERT(VARCHAR(8), @StartDate, 112) AS INT),
        @StartDate,
        YEAR(@StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate)
    );
    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END;

