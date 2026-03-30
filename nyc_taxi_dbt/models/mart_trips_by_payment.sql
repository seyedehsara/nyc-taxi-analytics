{{ config(
    materialized='table',
    s3_data_dir='s3://nyc-taxi-data-lake-sara/transformed/',
    s3_data_naming='table_unique'
) }}

SELECT
    payment_type,
    payment_type_name,
    COUNT(*) AS total_trips,
    ROUND(AVG(fare_amount), 2) AS avg_fare,
    ROUND(AVG(tip_amount), 2) AS avg_tip,
    ROUND(SUM(total_amount), 2) AS total_revenue
FROM {{ ref('stg_yellow_taxi') }}
GROUP BY payment_type, payment_type_name
ORDER BY total_trips DESC