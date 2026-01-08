USE ConferenceDB;
GO

SELECT 'Conferences' AS TableName, COUNT(*) AS TotalRows FROM Conferences
UNION ALL
SELECT 'Sections', COUNT(*) FROM Sections
UNION ALL
SELECT 'Speakers', COUNT(*) FROM Speakers
UNION ALL
SELECT 'Locations', COUNT(*) FROM Locations
UNION ALL
SELECT 'Halls', COUNT(*) FROM Halls
UNION ALL
SELECT 'Presentations', COUNT(*) FROM Presentations;

SELECT TOP 50
    c.Title AS Conference,
    p.StartTime,
    p.Title AS Presentation_Topic,
    s.FirstName + ' ' + s.LastName AS Speaker,
    s.AcademicDegree,
    h.HallName,
    l.LocationName
FROM Presentations p
JOIN Sections sec ON p.SectionID = sec.SectionID
JOIN Conferences c ON sec.ConferenceID = c.ConferenceID
JOIN Speakers s ON p.SpeakerID = s.SpeakerID
JOIN Halls h ON p.HallID = h.HallID
JOIN Locations l ON h.LocationID = l.LocationID
ORDER BY c.Title, p.StartTime;


SELECT 
    MIN(StartDate) AS FirstConference,
    MAX(StartDate) AS LastConference,
    DATEDIFF(YEAR, MIN(StartDate), MAX(StartDate)) AS YearsOfHistory
FROM Conferences;


SELECT COUNT(*) AS InvalidDatesCount
FROM Presentations p
JOIN Sections s ON p.SectionID = s.SectionID
JOIN Conferences c ON s.ConferenceID = c.ConferenceID
WHERE p.StartTime < c.StartDate OR p.StartTime > DATEADD(DAY, 1, c.EndDate);