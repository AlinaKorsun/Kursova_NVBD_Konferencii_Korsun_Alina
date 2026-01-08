USE ConferenceDB;
GO

-- «м≥нюЇмо л≥м≥т з 50 на 100 символ≥в
ALTER TABLE Speakers ALTER COLUMN Country NVARCHAR(100);
GO