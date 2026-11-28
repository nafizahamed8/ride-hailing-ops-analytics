import pandas as pd

df = pd.read_csv('Uber%20Request%20Data.csv')
print(df.shape)
print(df.columns.tolist())
print(df['Status'].value_counts())
print(df['Pickup point'].value_counts())
print(df.isna().sum())
print(df['Request id'].is_unique)

print(df.shape)
print(df['Status'].value_counts())

check = df.assign(no_driver=df['Driver id'].isna(), no_drop=df['Drop timestamp'].isna())
print(check.groupby('Status')[['no_driver', 'no_drop']].sum())

df['request_ts'] = pd.to_datetime(df['Request timestamp'], format='mixed', dayfirst=True)
print(df['request_ts'].min(), df['request_ts'].max())

df['hour'] = df['request_ts'].dt.hour
print(pd.crosstab(df['hour'], [df['Pickup point'], df['Status']]))
print((pd.crosstab(df['Pickup point'], df['Status'], normalize='index') * 100).round(1))