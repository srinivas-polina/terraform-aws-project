# Defining the AWS region variable.
variable "aws_region" {
  type = string
}

# Defining the project name variable.
variable "project_name" {
  type = string
}

# Defining the environment variable.
variable "environment" {
  type = string
}

# Defining the script bucket name variable.
variable "script_bucket_name" {
  type = string
}

# Defining the data bucket name variable.
variable "data_bucket_name" {
  type = string
}

# Defining the Glue script local path.
variable "glue_script_local_path" {
  type = string
}

# Defining the Glue script S3 key.
variable "glue_script_s3_key" {
  type = string
}

# Defining the output prefix variable.
variable "output_prefix" {
  type = string
}

# Defining the Glue temp prefix variable.
variable "glue_temp_prefix" {
  type = string
}

# Defining the Glue job name variable.
variable "glue_job_name" {
  type = string
}

# Defining the Lambda script local path variable.
variable "lambda_script_local_path" {
  type = string
}

# Defining the Lambda function name variable.
variable "lambda_function_name" {
  type = string
}

# Defining the Lambda timeout variable.
variable "lambda_timeout" {
  type = number
}

# Defining the Redshift cluster identifier variable.
variable "redshift_cluster_identifier" {
  type = string
}

# Defining the Redshift database variable.
variable "redshift_database" {
  type = string
}

# Defining the Redshift database user variable.
variable "redshift_db_user" {
  type = string
}

# Defining the Redshift IAM role ARN variable.
variable "redshift_role_arn" {
  type = string
}

# Defining the table schema variable.
variable "table_schema" {
  type = string
}

# Defining the table name variable.
variable "table_name" {
  type = string
}