USE ConferenceDB;
GO

BEGIN TRANSACTION; -- Починаємо транзакцію (щоб якщо щось піде не так, нічого не зламалось)

    -- 1. Знаходимо ID найстарішої конференції
    DECLARE @OldestConfID INT;
    SELECT TOP 1 @OldestConfID = ConferenceID 
    FROM Conferences 
    ORDER BY StartDate ASC;

    PRINT 'Змінюємо дату для конференції ID: ' + CAST(@OldestConfID AS NVARCHAR);

    -- 2. Переносимо виступи цієї конференції на 2 роки назад
    -- (Робимо це ПЕРЕД зміною дат конференції, щоб не порушити логіку, хоча тут порядок не критичний)
    UPDATE p
    SET p.StartTime = DATEADD(YEAR, -1, p.StartTime)
    FROM Presentations p
    INNER JOIN Sections s ON p.SectionID = s.SectionID
    WHERE s.ConferenceID = @OldestConfID;

    -- 3. Переносимо саму конференцію на 2 роки назад
    UPDATE Conferences
    SET StartDate = DATEADD(YEAR, -1, StartDate),
        EndDate = DATEADD(YEAR, -1, EndDate),
        Title = Title + ' (Historic)' -- Додамо помітку в назву, просто для краси
    WHERE ConferenceID = @OldestConfID;

COMMIT TRANSACTION; -- Зберігаємо зміни
PRINT 'Готово! Історія розширена.';
GO