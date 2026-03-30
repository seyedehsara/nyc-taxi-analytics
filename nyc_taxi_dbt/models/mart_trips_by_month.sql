{{ config(
    materialized='table',
    s3_data_dir='s3://nyc-taxi-data-lake-sara/transformed/',
    s3_data_naming='table_unique'
) }}

SELECT
    pickup_year,
    pickup_month,
    COUNT(*) AS total_trips,
    ROUND(AVG(trip_distance), 2) AS avg_distance,
    ROUND(AVG(fare_amount), 2) AS avg_fare,
    ROUND(AVG(trip_duration_minutes), 2) AS avg_duration_minutes,
    ROUND(SUM(total_amount), 2) AS total_revenue
FROM {{ ref('stg_yellow_taxi') }}
GROUP BY pickup_year, pickup_month
ORDER BY pickup_year, pickup_month