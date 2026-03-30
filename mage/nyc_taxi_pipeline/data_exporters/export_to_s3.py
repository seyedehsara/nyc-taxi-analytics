import boto3
import pandas as pd
import io
import os

@data_exporter
def export_data_to_s3(df, *args, **kwargs):
    bucket_name = 'nyc-taxi-data-lake-sara'
    
    # Fix: convert to DataFrame if needed
    if isinstance(df, list):
        df = pd.DataFrame(df)
    
    s3_client = boto3.client(
        's3',
        region_name='eu-west-1',
        aws_access_key_id=os.environ['AWS_ACCESS_KEY_ID'],
        aws_secret_access_key=os.environ['AWS_SECRET_ACCESS_KEY']
    )
    
    # Upload partitioned by year and month
    for (year, month), group_df in df.groupby(['pickup_year', 'pickup_month']):
        buffer = io.BytesIO()
        group_df.to_parquet(buffer, index=False)
        buffer.seek(0)
        
        s3_key = f"raw/year={year}/month={month:02d}/yellow_taxi_{year}_{month:02d}.parquet"
        
        s3_client.put_object(
            Bucket=bucket_name,
            Key=s3_key,
            Body=buffer.getvalue()
        )
        
        print(f"Uploaded: s3://{bucket_name}/{s3_key} ({len(group_df)} rows)")
    
    print("All files uploaded to S3 successfully!")