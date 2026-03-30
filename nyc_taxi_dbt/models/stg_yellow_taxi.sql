{{ config(
    materialized='table',
    s3_data_dir='s3://nyc-taxi-data-lake-sara/transformed/',
    s3_data_naming='table_unique',
    partitioned_by=['pickup_year', 'pickup_month']
) }}

SELECT
    VendorID,
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    passenger_count,
    trip_distance,
    RatecodeID,
    PULocationID,
    DOLocationID,
    payment_type,
    CASE payment_type
        WHEN 1 THEN 'Credit card'
        WHEN 2 THEN 'Cash'
        WHEN 3 THEN 'No charge'
        WHEN 4 THEN 'Dispute'
        WHEN 5 THEN 'Unknown'
        ELSE 'Other'
    END AS payment_type_name,
    fare_amount,
    tip_amount,
    total_amount,
    trip_duration_minutes,
    pickup_year,
    pickup_month
FROM nyc_taxi_db.raw
WHERE
    fare_amount > 0
    AND trip_distance > 0
    AND passenger_count > 0
    AND trip_duration_minutes BETWEEN 1 AND 180