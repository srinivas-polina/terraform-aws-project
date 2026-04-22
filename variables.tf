# Defining the AWS region.
variable "aws_region" {
  type = string
}

# Defining the project name.
variable "project_name" {
  type = string
}

# Defining the environment name.
variable "environment" {
  type = string
}

# Defining the script bucket name.
variable "script_bucket_name" {
  type = string
}

# Defining the data bucket name.
variable "data_bucket_name" {
  type = string
}

# Defining the force destroy flag.
variable "force_destroy" {
  type = bool
}

# Defining the local Glue script path.
variable "glue_script_local_path" {
  type = string
}

# Defining the Glue script S3 key.
variable "glue_script_s3_key" {
  type = string
}

# Defining the output prefix.
variable "output_prefix" {
  type = string
}

# Defining the Glue temp prefix.
variable "glue_temp_prefix" {
  type = string
}

# Defining the Glue job name.
variable "glue_job_name" {
  type = string
}

# Defining the local Lambda script path.
variable "lambda_script_local_path" {
  type = string
}

# Defining the Lambda function name.
variable "lambda_function_name" {
  type = string
}

# Defining the Lambda timeout.
variable "lambda_timeout" {
  type = number
}

# Defining the Redshift cluster identifier.
variable "cluster_identifier" {
  type = string
}

# Defining the Redshift database name.
variable "database_name" {
  type = string
}

# Defining the Redshift admin username.
variable "admin_username" {
  type = string
}

# Defining the Redshift admin password.
variable "admin_password" {
  type      = string
  sensitive = true
}

# Defining the Redshift node type.
variable "node_type" {
  type = string
}

# Defining the Redshift cluster type.
variable "cluster_type" {
  type = string
}

# Defining the target schema.
variable "table_schema" {
  type = string
}

# Defining the target table.
variable "table_name" {
  type = string
}