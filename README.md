## 🎯 Problem Statement

New York City generates millions of taxi trips every month, and the NYC Taxi & 
Limousine Commission (TLC) publishes this data publicly as raw parquet files. 
However, these raw files are not immediately useful for analysis — they contain 
invalid records, missing values, and are not organized for efficient querying.

**The problem:** How can we automatically ingest, clean, store, and visualize 
NYC taxi trip data in a scalable, reproducible, and cloud-native way?

**Our solution:** We built a complete end-to-end batch data pipeline that:
- Automatically downloads raw NYC Taxi parquet files every month
- Cleans and validates the data (removing ~11.6% invalid records)
- Stores the cleaned data in a partitioned data lake on AWS S3
- Makes the data queryable via a serverless data warehouse (AWS Athena)
- Transforms raw data into analytical models using dbt
- Visualizes key insights in an interactive Looker Studio dashboard

The entire infrastructure is provisioned automatically using Terraform 
(Infrastructure as Code), making the project fully reproducible by anyone 
with an AWS account.

---

# 🚕 NYC Yellow Taxi Analytics Pipeline

An end-to-end data engineering pipeline that ingests, processes, and visualizes 
NYC Yellow Taxi trip data using modern cloud technologies on AWS.

## 📊 Live Dashboard

👉 [View NYC Yellow Taxi Analytics Dashboard](https://lookerstudio.google.com/reporting/3940790a-8bb6-437f-99b8-43606447ab35)

The dashboard contains two tiles:
- **NYC Taxi Trips by Month (2024)** — temporal distribution of trips across Q1 2024
- **NYC Taxi Trips by Payment Type (2024)** — categorical breakdown by payment method

---

## 🏗️ Architecture
```
NYC TLC Website (raw parquet files)
          ↓
    Mage (orchestration)
    ├── Block 1: Download NYC Taxi data
    ├── Block 2: Clean & validate data
    └── Block 3: Upload to S3 (partitioned)
          ↓
    AWS S3 (data lake)
    s3://nyc-taxi-data-lake-sara/raw/year=2024/month=XX/
          ↓
    AWS Glue Crawler (auto-detects schema)
          ↓
    AWS Athena (serverless query engine)
          ↓
    dbt (SQL transformations)
    ├── stg_yellow_taxi
    ├── mart_trips_by_month
    └── mart_trips_by_payment
          ↓
    Looker Studio (dashboard)
```

---

## 🛠️ Technology Stack

| Layer | Technology |
|---|---|
| Cloud | Amazon Web Services (AWS) — eu-west-1 |
| Infrastructure as Code | Terraform v1.14.7 |
| Workflow Orchestration | Mage AI (Docker) |
| Data Lake | AWS S3 |
| Schema Detection | AWS Glue Crawler |
| Data Warehouse | AWS Athena |
| Transformations | dbt (dbt-athena-community) |
| Dashboard | Google Looker Studio |
| Version Control | GitHub |
| Language | Python 3.13 |

---

## 📦 Dataset

- **Source:** NYC Taxi & Limousine Commission (TLC)
- **Dataset:** Yellow Taxi Trip Records 2024 (January – March)
- **Raw rows:** ~9,554,778
- **Cleaned rows:** 8,447,694 (88.4% retention rate)
- **Format:** Apache Parquet
- **Download URL:** https://d37ci6vzurychx.cloudfront.net/trip-data/

---

## 📁 Project Structure
```
nyc-taxi-analytics/
├── project/                    ← Terraform IaC
│   ├── main.tf                 ← S3, Glue, Athena, IAM resources
│   ├── variables.tf            ← configurable variables
│   ├── outputs.tf              ← resource outputs
│   └── terraform.tfvars        ← variable values
├── mage/                       ← Mage orchestration
│   ├── docker-compose.yml      ← Docker setup
│   └── nyc_taxi_pipeline/
│       ├── data_loaders/
│       │   └── load_nyc_taxi_data.py
│       ├── transformers/
│       │   └── transform_nyc_taxi_data.py
│       └── data_exporters/
│           └── export_to_s3.py
├── nyc_taxi_dbt/               ← dbt transformations
│   ├── dbt_project.yml
│   └── models/
│       ├── stg_yellow_taxi.sql
│       ├── mart_trips_by_month.sql
│       └── mart_trips_by_payment.sql
└── README.md
```

---

## 🚀 How to Reproduce

### Prerequisites
- AWS account with IAM user (permissions: S3, Glue, Athena, IAM)
- AWS CLI installed and configured (`aws configure`)
- Terraform v1.x installed
- Docker Desktop installed and running
- Python 3.8+
- dbt: `pip install dbt-athena-community`

---

### Step 1 — Clone the repository
```bash
git clone https://github.com/seyedehsara/nyc-taxi-analytics.git
cd nyc-taxi-analytics
```

---

### Step 2 — Deploy AWS infrastructure with Terraform
```bash
cd project
terraform init
terraform plan
terraform apply
```

This creates the following AWS resources:
- S3 bucket for data lake (`nyc-taxi-data-lake-sara`)
- S3 bucket for Athena query results
- AWS Glue database (`nyc_taxi_db`) and crawler
- AWS Athena workgroup (`nyc-taxi-workgroup`)
- IAM roles and policies for Glue

---

### Step 3 — Start Mage and run the ingestion pipeline
```bash
cd mage
docker-compose up
```

1. Open your browser at `http://localhost:6789`
2. Log in with `admin@admin.com` / `admin`
3. Open the `nyc_taxi_ingestion` pipeline
4. Click **Execute with upstream blocks** to run all 3 blocks
5. Verify data appears in your S3 bucket

The pipeline will:
- Download Yellow Taxi parquet files for Jan-Mar 2024
- Clean and validate ~9.5M rows → ~8.4M clean rows
- Upload partitioned parquet files to S3

---

### Step 4 — Run the Glue Crawler
1. Go to **AWS Console → Glue → Crawlers**
2. Select `nyc-taxi-crawler` → click **Run crawler**
3. Wait ~1 minute for status to show `Completed`

---

### Step 5 — Create the Athena table
Go to **AWS Console → Athena → Query editor** and run:
```sql
DROP TABLE IF EXISTS nyc_taxi_db.raw;

CREATE EXTERNAL TABLE nyc_taxi_db.raw (
    VendorID INT,
    tpep_pickup_datetime TIMESTAMP,
    tpep_dropoff_datetime TIMESTAMP,
    passenger_count DOUBLE,
    trip_distance DOUBLE,
    RatecodeID DOUBLE,
    store_and_fwd_flag STRING,
    PULocationID INT,
    DOLocationID INT,
    payment_type INT,
    fare_amount DOUBLE,
    extra DOUBLE,
    mta_tax DOUBLE,
    tip_amount DOUBLE,
    tolls_amount DOUBLE,
    improvement_surcharge DOUBLE,
    total_amount DOUBLE,
    congestion_surcharge DOUBLE,
    airport_fee DOUBLE,
    trip_duration_minutes DOUBLE,
    pickup_year INT,
    pickup_month INT
)
PARTITIONED BY (year INT, month INT)
STORED AS PARQUET
LOCATION 's3://nyc-taxi-data-lake-sara/raw/'
TBLPROPERTIES ('parquet.compress'='SNAPPY');

MSCK REPAIR TABLE nyc_taxi_db.raw;

SELECT COUNT(*) FROM nyc_taxi_db.raw;
-- Expected: 8,447,694 rows
```

---

### Step 6 — Run dbt transformations
```bash
cd nyc_taxi_dbt
dbt debug    # verify connection
dbt run      # create all 3 models
```

This creates:
- `stg_yellow_taxi` — cleaned, partitioned staging table (8,447,694 rows)
- `mart_trips_by_month` — aggregated trips per month (3 rows)
- `mart_trips_by_payment` — aggregated trips by payment type (4 rows)

---

### Step 7 — View the dashboard
👉 [NYC Yellow Taxi Analytics Dashboard](https://lookerstudio.google.com/reporting/3940790a-8bb6-437f-99b8-43606447ab35)

---

## 📈 Key Results

### Trips by Month (Q1 2024)
| Month | Total Trips |
|---|---|
| January 2024 | ~2,700,000 |
| February 2024 | ~2,700,000 |
| March 2024 | ~3,000,000 |

March recorded the highest trip volume — approximately 11% more than January/February, indicating a spring seasonal uptick.

### Trips by Payment Type
| Payment Type | Total Trips | Share |
|---|---|---|
| Credit card | ~7,100,000 | 84.1% |
| Cash | ~1,300,000 | 15.4% |
| Dispute | ~30,000 | 0.4% |
| No charge | ~20,000 | 0.2% |

Credit card is overwhelmingly dominant at 84% of all trips, reflecting the broad shift toward cashless payments in NYC.

---

## ⚠️ Important Notes

- Never commit your AWS credentials to GitHub
- The `terraform.tfvars` file is excluded from the repository via `.gitignore`
- The Mage pipeline requires Docker to be running before starting
- Athena queries incur a cost of $5.00 per TB scanned — our dataset is small so costs are minimal

---

## 👤 Author

**Sara Hashemi**  
Data Engineering Zoomcamp — Capstone Project  
March 2026
