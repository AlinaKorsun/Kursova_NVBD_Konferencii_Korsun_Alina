USE ConferenceDB;
-- Видаляємо дані у зворотному порядку (щоб не ламати зв'язки)
DELETE FROM PresentationEquipment;
DELETE FROM Presentations;
DELETE FROM Sections;
DELETE FROM Conferences;
DELETE FROM Halls;
DELETE FROM Locations;
DELETE FROM Speakers;

-- Скидаємо лічильники ID на нуль
DBCC CHECKIDENT ('Speakers', RESEED, 0);
DBCC CHECKIDENT ('Conferences', RESEED, 0);
DBCC CHECKIDENT ('Locations', RESEED, 0);
DBCC CHECKIDENT ('Halls', RESEED, 0);
DBCC CHECKIDENT ('Sections', RESEED, 0);
DBCC CHECKIDENT ('Presentations', RESEED, 0);