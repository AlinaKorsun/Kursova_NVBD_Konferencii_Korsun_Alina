USE ConferenceDWH;
GO

-- 1. Видаляємо старий календар
DELETE FROM DimDate; 
-- (TRUNCATE не спрацює через зв'язки, тому DELETE)

-- 2. Заповнюємо наново з БІЛЬШИМ діапазоном (2010 - 2035)
DECLARE @StartDate DATE = '20100101'; -- Було 2014, ставимо 2010 про всяк випадок
DECLARE @EndDate DATE = '20351231';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO DimDate (
        DateKey, FullDate, Year, Quarter, Month, MonthName, DayOfWeek, DayName, IsWeekend
    )
    SELECT 
        CAST(CONVERT(VARCHAR(8), @StartDate, 112) AS INT),
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate),
        DATEPART(WEEKDAY, @StartDate),
        DATENAME(WEEKDAY, @StartDate),
        CASE WHEN DATEPART(WEEKDAY, @StartDate) IN (1, 7) THEN 1 ELSE 0 END;

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END
PRINT 'Календар оновлено!';