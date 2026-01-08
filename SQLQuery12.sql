USE ConferenceDWH;
CREATE TABLE dbo.DimHalls (
    HallKey INT IDENTITY(1,1) PRIMARY KEY, -- Суррогатний ключ
    HallID INT,                            -- Бізнес-ключ з джерела
    HallName NVARCHAR(255),
    Capacity INT,
    SizeCategory NVARCHAR(50)              -- <--- Ось це поле ми заповнимо через Conditional Split
);


USE ConferenceDWH;
-- Перевірка кількості записів
SELECT 'DimHalls' as TableName, COUNT(*) as Cnt FROM ConferenceDWH.dbo.DimHalls
UNION ALL
SELECT 'FactStats', COUNT(*) FROM dbo.FactYearlyStats
UNION ALL
SELECT 'DimSpeakers', COUNT(*) FROM dbo.DimSpeaker;