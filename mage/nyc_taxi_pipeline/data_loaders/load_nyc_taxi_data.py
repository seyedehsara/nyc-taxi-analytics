import requests
import pandas as pd
import io

@data_loader
def load_data(*args, **kwargs):
    # We download Yellow Taxi data for 2024
    # months 1 to 6 (Jan-Jun)
    base_url = "https://d37ci6vzurychx.cloudfront.net/trip-data"
    
    all_dfs = []
    
    for month in range(1, 4):
        month_str = str(month).zfill(2)
        url = f"{base_url}/yellow_tripdata_2024-{month_str}.parquet"
        print(f"Downloading: {url}")
        
        response = requests.get(url)
        df = pd.read_parquet(io.BytesIO(response.content))
        df['month'] = month
        all_dfs.append(df)
        print(f"Month {month_str}: {len(df)} rows loaded")
    
    combined_df = pd.concat(all_dfs, ignore_index=True)
    print(f"Total rows: {len(combined_df)}")
    
    return combined_df