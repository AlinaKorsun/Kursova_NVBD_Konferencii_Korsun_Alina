-- ѕерев≥р€Їмо, ск≥льки запис≥в потрапило у таблицю факт≥в
USE ConferenceDWH
SELECT COUNT(*) AS TotalPresentations
FROM dbo.FactPresentation;

-- ƒивимось на перш≥ 10 р€дк≥в, щоб перев≥рити, чи п≥дт€гнулис€ ключ≥ (немаЇ NULL там, де не треба)
SELECT TOP 10 *
FROM dbo.FactPresentation;

USE ConferenceDWH;

SELECT 'DimSpeaker' AS TableName, COUNT(*) AS Row_Count FROM dbo.DimSpeaker
UNION ALL
SELECT 'DimLocation', COUNT(*) FROM dbo.DimLocation
UNION ALL
SELECT 'DimSection', COUNT(*) FROM dbo.DimSection
UNION ALL
SELECT 'DimEquipment', COUNT(*) FROM dbo.DimEquipment;

USE ConferenceDB; -- ¬аша початкова база (не DWH!)
SELECT COUNT(*) FROM dbo.Equipment;

USE ConferenceDWH;
ALTER TABLE dbo.DimEquipment
ALTER COLUMN EquipmentName NVARCHAR(200); -- «б≥льшуЇмо л≥м≥т до 200 символ≥в