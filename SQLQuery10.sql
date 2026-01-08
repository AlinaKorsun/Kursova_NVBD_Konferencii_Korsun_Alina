CREATE DATABASE ConferenceDWH;
GO
USE ConferenceDWH;
GO

-- 1. ВИМІРИ (DIMENSIONS)

-- Вимір Часу 
CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,        
    FullDate DATE,
    Year INT,
    Quarter INT,
    Month INT,
    MonthName NVARCHAR(20),
    DayOfWeek INT,
    DayName NVARCHAR(20),
    IsWeekend BIT
);

-- Вимір Спікера (SCD Type 2 - відстежуємо зміни)
CREATE TABLE DimSpeaker (
    SpeakerKey INT PRIMARY KEY IDENTITY(1,1), -- Суррогатний ключ
    SpeakerSourceID INT,                      -- ID з оригінальної бази
    FullName NVARCHAR(100),                   -- Об'єднаємо First+Last
    Company NVARCHAR(100),
    AcademicDegree NVARCHAR(50),
    Country NVARCHAR(100),
    -- Поля для SCD Type 2 (історичність):
    ValidFrom DATETIME DEFAULT GETDATE(),
    ValidTo DATETIME NULL,                    -- NULL означає "актуальний запис"
    IsCurrent BIT DEFAULT 1                   -- 1 = актуальний
);

-- Вимір Локації (Денормалізований: Зал + Локація разом)
CREATE TABLE DimLocation (
    LocationKey INT PRIMARY KEY IDENTITY(1,1),
    HallSourceID INT,
    HallName NVARCHAR(50),
    Capacity INT,
    LocationName NVARCHAR(100),
    City NVARCHAR(50)
);

-- Вимір Секції (Секція + Конференція)
CREATE TABLE DimSection (
    SectionKey INT PRIMARY KEY IDENTITY(1,1),
    SectionSourceID INT,
    SectionName NVARCHAR(100),
    ConferenceTitle NVARCHAR(200),
    ConferenceYear INT
);


-- 2. ФАКТИ (FACTS)

CREATE TABLE FactPresentation (
    FactID INT PRIMARY KEY IDENTITY(1,1),
    -- Зовнішні ключі на виміри
    SpeakerKey INT FOREIGN KEY REFERENCES DimSpeaker(SpeakerKey),
    LocationKey INT FOREIGN KEY REFERENCES DimLocation(LocationKey),
    SectionKey INT FOREIGN KEY REFERENCES DimSection(SectionKey),
    DateKey INT FOREIGN KEY REFERENCES DimDate(DateKey),
    
    -- Метрики (Measures)
    DurationMinutes INT,
    AttendeesCountEstimate INT, -- Згенеруємо випадково в ETL (наприклад, 80% від Capacity)
    TopicPopularityScore INT    -- Теж згенеруємо (для краси звітів)
);

USE ConferenceDWH;
GO

-- 5-й Вимір: Обладнання
CREATE TABLE DimEquipment (
    EquipmentKey INT PRIMARY KEY IDENTITY(1,1),
    EquipmentSourceID INT,
    EquipmentName NVARCHAR(100)
);

-- 2-й Факт: Потреба в обладнанні на виступах
CREATE TABLE FactEquipmentUsage (
    FactID INT PRIMARY KEY IDENTITY(1,1),
    PresentationKey INT FOREIGN KEY REFERENCES FactPresentation(FactID), -- Зв'язок з фактом виступу (опціонально) або напряму з вимірами
    EquipmentKey INT FOREIGN KEY REFERENCES DimEquipment(EquipmentKey),
    DateKey INT FOREIGN KEY REFERENCES DimDate(DateKey),
    Quantity INT DEFAULT 1
);