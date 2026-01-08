CREATE DATABASE ConferenceDB;
GO

USE ConferenceDB;
GO

CREATE TABLE Locations (
    LocationID INT PRIMARY KEY IDENTITY(1,1),
    LocationName NVARCHAR(100),
    Address NVARCHAR(200),
    City NVARCHAR(50)
);

CREATE TABLE Halls (
    HallID INT PRIMARY KEY IDENTITY(1,1),
    LocationID INT FOREIGN KEY REFERENCES Locations(LocationID),
    HallName NVARCHAR(50),
    Capacity INT
);

CREATE TABLE Speakers (
    SpeakerID INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Email NVARCHAR(100),
    Company NVARCHAR(100),
    AcademicDegree NVARCHAR(50),
    Country NVARCHAR(50)
);

CREATE TABLE Conferences (
    ConferenceID INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(200),
    StartDate DATE,
    EndDate DATE,
    Description NVARCHAR(MAX),
    CHECK (EndDate >= StartDate)
);

CREATE TABLE Sections (
    SectionID INT PRIMARY KEY IDENTITY(1,1),
    ConferenceID INT FOREIGN KEY REFERENCES Conferences(ConferenceID),
    SectionName NVARCHAR(100)
);

CREATE TABLE Equipment (
    EquipmentID INT PRIMARY KEY IDENTITY(1,1),
    EquipmentName NVARCHAR(50)
);

CREATE TABLE Presentations (
    PresentationID INT PRIMARY KEY IDENTITY(1,1),
    SectionID INT FOREIGN KEY REFERENCES Sections(SectionID),
    SpeakerID INT FOREIGN KEY REFERENCES Speakers(SpeakerID),
    HallID INT FOREIGN KEY REFERENCES Halls(HallID),
    Title NVARCHAR(200),
    Abstract NVARCHAR(MAX),
    StartTime DATETIME,
    DurationMinutes INT DEFAULT 45
);

CREATE TABLE PresentationEquipment (
    PresentationID INT FOREIGN KEY REFERENCES Presentations(PresentationID),
    EquipmentID INT FOREIGN KEY REFERENCES Equipment(EquipmentID),
    PRIMARY KEY (PresentationID, EquipmentID)
);

-- 4. Заповнюємо довідник обладнання (це краще зробити одразу тут)
INSERT INTO Equipment (EquipmentName) VALUES 
('Projector'), ('Microphone'), ('Whiteboard'), ('Laptop'), ('Laser Pointer');