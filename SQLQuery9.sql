USE ConferenceDWH;
GO
-- Додаємо порожню колонку в таблицю
ALTER TABLE DimLocation ADD SizeCategory NVARCHAR(20);
GO
-- Очищаємо таблицю, щоб перезалити дані правильно
TRUNCATE TABLE DimLocation;

USE ConferenceDWH;
GO

-- 1. Очищаємо таблицю (DELETE дозволений, навіть якщо є зв'язки, за умови що таблиця фактів порожня)
DELETE FROM DimLocation;

-- 2. Скидаємо лічильник ID на початок (щоб ID знову почалися з 1)
DBCC CHECKIDENT ('DimLocation', RESEED, 0);

-- Перевіримо, чи колонка SizeCategory на місці (вона має бути в кінці)
SELECT TOP 5 * FROM DimLocation;


USE ConferenceDWH;
SELECT TOP 20 * FROM DimLocation;

USE ConferenceDWH;
SELECT TOP 20 * FROM DimSpeaker;



USE ConferenceDWH;
GO

-- 1. Очищаємо таблицю (DELETE дозволений, навіть якщо є зв'язки, за умови що таблиця фактів порожня)
DELETE FROM FactPresentation;

DELETE FROM DimSpeaker;
DBCC CHECKIDENT ('DimSpeaker', RESEED, 0);

DELETE FROM DimSection;
DBCC CHECKIDENT ('DimSection', RESEED, 0);

DELETE FROM DimLocation;
DBCC CHECKIDENT ('DimLocation', RESEED, 0);


USE ConferenceDWH;
SELECT 
    COUNT(*) AS TotalPresentations, 
    MIN(DurationMinutes) AS MinDuration,
    MAX(DurationMinutes) AS MaxDuration
FROM FactPresentation;

USE ConferenceDWH;
ALTER TABLE dbo.DimSpeaker
ADD Email NVARCHAR(100) NULL; -- Виберіть відповідний тип даних та довжину