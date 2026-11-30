import os
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

url = URL.create('postgresql+psycopg2', username='postgres',
                 password=os.environ['PGPASSWORD'],
                 host='localhost', port=5432, database='rides_bi')
engine = create_engine(url)

df = pd.read_csv('stg_requests.csv', parse_dates=['request_ts', 'drop_ts'])
df['request_date'] = pd.to_datetime(df['request_date']).dt.date
df['driver_id'] = df['driver_id'].astype('Int64')   # whole numbers, blanks stay NULL

df.to_sql('stg_requests', engine, if_exists='replace', index=False)
print(len(df), 'rows loaded')