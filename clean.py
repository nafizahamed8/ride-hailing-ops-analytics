import json
import pandas as pd

df = pd.read_csv('Uber%20Request%20Data.csv')
df.columns = df.columns.str.strip().str.lower().str.replace(' ', '_')
df = df.rename(columns={'request_timestamp': 'request_ts', 'drop_timestamp': 'drop_ts'})

for col in ['request_ts', 'drop_ts']:
    df[col] = pd.to_datetime(df[col], format='mixed', dayfirst=True, errors='coerce')

print(df['request_ts'].min(), df['request_ts'].max())
print(df['request_ts'].isna().sum(), 'unparsed request timestamps')   # expect 0
print(df['drop_ts'].isna().sum(), 'blank drop timestamps')            # expect 3914

df['request_date'] = df['request_ts'].dt.date
df['hour'] = df['request_ts'].dt.hour
df['trip_minutes'] = (df['drop_ts'] - df['request_ts']).dt.total_seconds() / 60

slots = json.load(open('time_slots.json'))['slots']

def slot_for(hour):
    for s in slots:
        if s['start'] < s['end']:
            if s['start'] <= hour < s['end']:
                return s['name']
        elif hour >= s['start'] or hour < s['end']:
            return s['name']
    return 'Unassigned'

df['time_slot'] = df['hour'].apply(slot_for)
assert (df['time_slot'] != 'Unassigned').all()
assert len(df) == 6745

print(df.groupby(['time_slot', 'pickup_point', 'status']).size().unstack(fill_value=0))
df.to_csv('stg_requests.csv', index=False)

df['unmet'] = df['status'] != 'Trip Completed'
print(df.groupby('hour')['unmet'].sum().sort_values(ascending=False).head(8))