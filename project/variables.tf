variable "aws_region" {
  description = "AWS region"
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project name used for naming resources"
  default     = "nyc-taxi"
}

variable "s3_bucket_name" {
  description = "Name of the S3 data lake bucket"
  default     = "nyc-taxi-data-lake-sara"
}

variable "glue_database_name" {
  description = "Name of the Glue catalog database"
  default     = "nyc_taxi_db"
}