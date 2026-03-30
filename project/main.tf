terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ───────────────────────────────
# S3 BUCKET (Data Lake)
# ───────────────────────────────
resource "aws_s3_bucket" "data_lake" {
  bucket        = var.s3_bucket_name
  force_destroy = true

  tags = {
    Name        = "${var.project_name}-data-lake"
    Environment = "dev"
  }
}

resource "aws_s3_bucket_versioning" "data_lake_versioning" {
  bucket = aws_s3_bucket.data_lake.id
  versioning_configuration {
    status = "Enabled"
  }
}

# ───────────────────────────────
# S3 BUCKET (Athena Query Results)
# ───────────────────────────────
resource "aws_s3_bucket" "athena_results" {
  bucket        = "${var.s3_bucket_name}-athena-results"
  force_destroy = true

  tags = {
    Name        = "${var.project_name}-athena-results"
    Environment = "dev"
  }
}

# ───────────────────────────────
# GLUE DATABASE (Schema for Athena)
# ───────────────────────────────
resource "aws_glue_catalog_database" "nyc_taxi_db" {
  name        = var.glue_database_name
  description = "NYC Taxi data catalog database"
}

# ───────────────────────────────
# ATHENA WORKGROUP
# ───────────────────────────────
resource "aws_athena_workgroup" "nyc_taxi" {
  name          = "${var.project_name}-workgroup"
  force_destroy = true

  configuration {
    result_configuration {
      output_location = "s3://${aws_s3_bucket.athena_results.bucket}/results/"
    }
  }

  tags = {
    Name        = "${var.project_name}-workgroup"
    Environment = "dev"
  }
}

# ───────────────────────────────
# IAM ROLE (Glue + S3 access)
# ───────────────────────────────
resource "aws_iam_role" "glue_role" {
  name = "${var.project_name}-glue-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy" "glue_s3_policy" {
  name = "${var.project_name}-glue-s3-policy"
  role = aws_iam_role.glue_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          aws_s3_bucket.data_lake.arn,
          "${aws_s3_bucket.data_lake.arn}/*",
          aws_s3_bucket.athena_results.arn,
          "${aws_s3_bucket.athena_results.arn}/*"
        ]
      }
    ]
  })
}

# ───────────────────────────────
# GLUE CRAWLER (auto-detects schema)
# ───────────────────────────────
resource "aws_glue_crawler" "nyc_taxi" {
  database_name = aws_glue_catalog_database.nyc_taxi_db.name
  name          = "${var.project_name}-crawler"
  role          = aws_iam_role.glue_role.arn

  s3_target {
    path = "s3://${aws_s3_bucket.data_lake.bucket}/raw/"
  }

  tags = {
    Name        = "${var.project_name}-crawler"
    Environment = "dev"
  }
}