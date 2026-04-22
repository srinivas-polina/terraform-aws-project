terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
  backend "s3" {}
}

module "storage" {
  source = "./modules/storage"
  project_name = var.project_name
  environment = var.environment
  script_bucket_name = var.script_bucket_name
  data_bucket_name = var.data_bucket_name
  force_destroy = var.force_destroy
}

module "warehouse" {
  source = "./modules/warehouse"

  project_name       = var.project_name
  environment        = var.environment
  cluster_identifier = var.cluster_identifier
  database_name      = var.database_name
  admin_username     = var.admin_username
  admin_password     = var.admin_password
  node_type          = var.node_type
  cluster_type       = var.cluster_type

  data_bucket_name = module.storage.data_bucket_name
  output_prefix    = var.output_prefix
}

module "compute" {
  source = "./modules/compute"
  aws_region = var.aws_region
  project_name = var.project_name
  environment = var.environment
  script_bucket_name = module.storage.script_bucket_name
  data_bucket_name = module.storage.data_bucket_name
  glue_script_local_path = var.glue_script_local_path
  glue_script_s3_key = var.glue_script_s3_key
  output_prefix = var.output_prefix
  glue_temp_prefix = var.glue_temp_prefix
  glue_job_name = var.glue_job_name
  lambda_script_local_path = var.lambda_script_local_path
  lambda_function_name = var.lambda_function_name
  lambda_timeout = var.lambda_timeout
  redshift_cluster_identifier = module.warehouse.cluster_identifier
  redshift_database = var.database_name
  redshift_db_user = var.admin_username
  redshift_role_arn = module.warehouse.redshift_role_arn
  table_schema = var.table_schema
  table_name = var.table_name
}

# Allowing S3 to invoke the Lambda function.
resource "aws_lambda_permission" "allow_s3_invoke" {
  statement_id = "AllowS3Invoke"
  action = "lambda:InvokeFunction"
  function_name = module.compute.lambda_function_name
  principal = "s3.amazonaws.com"
  source_arn = module.storage.data_bucket_arn
}

# Creating S3 bucket notification to trigger Lambda on CSV files.
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = module.storage.data_bucket_id
  lambda_function {
    lambda_function_arn = module.compute.lambda_function_arn
    events = ["s3:ObjectCreated:*"]
    filter_prefix = "${var.output_prefix}/"
    filter_suffix = ".csv"
  }
  # Waiting until Lambda permission exists.
  depends_on = [aws_lambda_permission.allow_s3_invoke]
}