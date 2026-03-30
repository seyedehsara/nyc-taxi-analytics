import pandas as pd

@transformer
def transform(df, *args, **kwargs):
    print(f"Rows before cleaning: {len(df)}")
    
    # Remove rows with missing key fields
    df = df.dropna(subset=[
        'tpep_pickup_datetime',
        'tpep_dropoff_datetime',
        'PULocationID',
        'DOLocationID'
    ])
    
    # Remove trips with 0 or negative fare
    df = df[df['fare_amount'] > 0]
    
    # Remove trips with 0 passengers
    df = df[df['passenger_count'] > 0]
    
    # Remove trips with 0 or negative distance
    df = df[df['trip_distance'] > 0]
    
    # Fix column types
    df['tpep_pickup_datetime'] = pd.to_datetime(df['tpep_pickup_datetime'])
    df['tpep_dropoff_datetime'] = pd.to_datetime(df['tpep_dropoff_datetime'])
    df['PULocationID'] = df['PULocationID'].astype(int)
    df['DOLocationID'] = df['DOLocationID'].astype(int)
    
    # Add useful columns
    df['trip_duration_minutes'] = (
        df['tpep_dropoff_datetime'] - df['tpep_pickup_datetime']
    ).dt.total_seconds() / 60
    
    # Remove unrealistic durations
    df = df[df['trip_duration_minutes'].between(1, 180)]
    
    # Add partition column (for Athena partitioning later)
    df['pickup_year'] = df['tpep_pickup_datetime'].dt.year
    df['pickup_month'] = df['tpep_pickup_datetime'].dt.month
    
    print(f"Rows after cleaning: {len(df)}")
    
    return df