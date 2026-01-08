import pandas as pd
import random
from faker import Faker
from datetime import timedelta, datetime
from sqlalchemy import create_engine, text
import urllib

# --- НАЛАШТУВАННЯ ПІДКЛЮЧЕННЯ (ЗМІНИ ЦЕ) ---
SERVER_NAME = 'ALINA\LOCALHOST'  # <-- Встав сюди ім'я свого сервера (див. при вході в SSMS)
DATABASE_NAME = 'ConferenceDB'  # Ім'я твоєї бази даних

# Рядок підключення для Windows Authentication (Trusted_Connection=yes)
params = urllib.parse.quote_plus(
    f"DRIVER={{ODBC Driver 17 for SQL Server}};"
    f"SERVER={SERVER_NAME};"
    f"DATABASE={DATABASE_NAME};"
    f"Trusted_Connection=yes;"
)
engine = create_engine(f"mssql+pyodbc:///?odbc_connect={params}")

# --- ІНІЦІАЛІЗАЦІЯ ---
fake = Faker()
print("Підключення до бази встановлено. Починаємо генерацію...")

# Кількість даних
NUM_CONFERENCES = 1000
NUM_SPEAKERS = 5000 
YEARS_HISTORY = 10

# --- 1. ГЕНЕРАЦІЯ СПІКЕРІВ, ЛОКАЦІЙ, ЗАЛІВ ---
print("Генеруємо довідники...")

# Speakers
degrees = ['Bachelor', 'Master', 'PhD', 'Doctor of Science', 'Associate Professor', 'Professor']
speakers_data = []
for _ in range(NUM_SPEAKERS):
    speakers_data.append({
        'FirstName': fake.first_name(),
        'LastName': fake.last_name(),
        'Email': fake.email(),
        'Company': fake.company(),
        'AcademicDegree': random.choice(degrees),
        'Country': fake.country()
    })
df_speakers = pd.DataFrame(speakers_data)
# Записуємо в БД
df_speakers.to_sql('Speakers', con=engine, if_exists='append', index=False)
print(f"Залито {len(df_speakers)} спікерів.")

# Locations & Halls
locations_data = []
halls_data = []
hall_global_id = 1 # Нам треба знати ID залів, оскільки ми їх тільки що створили

# Оскільки ми вставляємо в БД, ID будуть автоінкрементні.
# Але для генерації виступів нам треба знати, які ID існують.
# Тому спочатку заллємо локації, а потім витягнемо їх ID, або спростимо логіку:
# Згенеруємо 50 локацій, заллємо їх.
loc_temp = []
for i in range(1, 51):
    loc_temp.append({
        'LocationName': fake.city() + " Convention Center", 
        'Address': fake.address(), 
        'City': fake.city()
    })
df_loc = pd.DataFrame(loc_temp)
df_loc.to_sql('Locations', con=engine, if_exists='append', index=False)

# Тепер Halls. Припустимо, що ID локацій пішли з 1 до 50 (якщо база чиста)
for loc_id in range(1, 51):
    for j in range(1, random.randint(3, 8)):
        halls_data.append({
            'LocationID': loc_id,
            'HallName': f"Hall {j}-{random.choice(['A','B','C'])}",
            'Capacity': random.choice([50, 100, 200, 500])
        })
df_halls = pd.DataFrame(halls_data)
df_halls.to_sql('Halls', con=engine, if_exists='append', index=False)
print("Локації та зали залито.")

# Отримуємо кількість залів з БД, щоб знати діапазон ID для виступів
with engine.connect() as conn:
    # Отримуємо список РЕАЛЬНИХ ID спікерів (щоб не потрапити в "дірку")
    speakers_res = conn.execute(text("SELECT SpeakerID FROM Speakers")).fetchall()
    valid_speaker_ids = [r[0] for r in speakers_res]

    # Отримуємо список РЕАЛЬНИХ ID залів
    halls_res = conn.execute(text("SELECT HallID FROM Halls")).fetchall()
    valid_hall_ids = [r[0] for r in halls_res]
    
    print(f"Зчитано {len(valid_speaker_ids)} спікерів та {len(valid_hall_ids)} залів.")

# --- 2. ГЕНЕРАЦІЯ КОНФЕРЕНЦІЙ ТА ВИСТУПІВ ---
print("Генеруємо конференції (це займе час)...")

# Генеруємо пачками, щоб не забити пам'ять
conferences_batch = []
sections_batch = []
presentations_batch = []

conf_id_counter = 1 # Умовний лічильник для зв'язку секцій
sect_id_counter = 1 

start_date_limit = datetime.now() - timedelta(days=365 * YEARS_HISTORY)

for i in range(NUM_CONFERENCES):
    # Конференція
    conf_start = fake.date_between(start_date=start_date_limit, end_date='now')
    duration = random.randint(1, 4)
    conf_end = conf_start + timedelta(days=duration)
    
    conferences_batch.append({
        'Title': fake.catch_phrase() + f" {conf_start.year}",
        'StartDate': conf_start,
        'EndDate': conf_end,
        'Description': fake.text(max_nb_chars=50)
    })
    
    # Секції (для цієї конф)
    current_conf_sections = [] # Зберігаємо ID секцій для цієї ітерації
    for _ in range(random.randint(3, 6)):
        sections_batch.append({
            'ConferenceID': conf_id_counter, # При заливці ID можуть зсунутися, але якщо база чиста, то ок. 
            # УВАГА: Для 100% точності краще спочатку залити Conf, отримати ID, потім Sections.
            # Але для лабораторної припустимо, що автоінкремент йде по порядку 1..1000
            'SectionName': random.choice(['IT', 'Business', 'Science', 'Art'])
        })
        current_conf_sections.append(sect_id_counter)
        sect_id_counter += 1
    
    # Виступи
    num_pres = random.randint(105, 125)
    for _ in range(num_pres):
        day_offset = random.randint(0, duration)
        pres_date = conf_start + timedelta(days=day_offset)
        pres_time = datetime.combine(pres_date, datetime.min.time()) + timedelta(hours=random.randint(9, 17))
        
        presentations_batch.append({
            'SectionID': random.choice(current_conf_sections),
            'SpeakerID': random.choice(valid_speaker_ids),     
            'HallID': random.choice(valid_hall_ids),
            'Title': fake.sentence(nb_words=5),
            'Abstract': "Sample abstract text...",
            'StartTime': pres_time,
            'DurationMinutes': 45
        })

    conf_id_counter += 1
    
    # Заливатимемо частинами кожні 100 конференцій
    if (i + 1) % 100 == 0:
        pd.DataFrame(conferences_batch).to_sql('Conferences', con=engine, if_exists='append', index=False)
        pd.DataFrame(sections_batch).to_sql('Sections', con=engine, if_exists='append', index=False)
        pd.DataFrame(presentations_batch).to_sql('Presentations', con=engine, if_exists='append', index=False)
        print(f"Оброблено {i + 1} конференцій...")
        conferences_batch = []
        sections_batch = []
        presentations_batch = []

print("Генерація завершена успішно!")