# Creating the IAM trust policy for Glue.
data "aws_iam_policy_document" "glue_assume_role" {
  # Creating one statement.
  statement {
    # Allowing assume role action.
    actions = ["sts:AssumeRole"]

    # Allowing Glue service.
    principals {
      # Setting principal type.
      type = "Service"
      # Allowing AWS Glue.
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

# Creating the IAM role for Glue.
resource "aws_iam_role" "glue_role" {
  # Setting the role name.
  name = "${var.project_name}-${var.environment}-glue-role"
  # Attaching the trust policy.
  assume_role_policy = data.aws_iam_policy_document.glue_assume_role.json
}

# Attaching AdministratorAccess to Glue role.
resource "aws_iam_role_policy_attachment" "glue_full_access" {
  # Referring to the Glue role.
  role = aws_iam_role.glue_role.name
  # Attaching AdministratorAccess.
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# Uploading the Glue script to S3.
resource "aws_s3_object" "glue_script" {
  # Referring to the script bucket.
  bucket = var.script_bucket_name
  # Setting the S3 object key.
  key = var.glue_script_s3_key
  # Reading the local Glue script.
  source = var.glue_script_local_path
  # Tracking file changes.
  etag = filemd5(var.glue_script_local_path)
}

# Creating the Glue job.
resource "aws_glue_job" "this" {
  # Setting the Glue job name.
  name = var.glue_job_name
  # Referring to the Glue IAM role.
  role_arn = aws_iam_role.glue_role.arn
  # Setting Glue version.
  glue_version = "5.0"
  # Setting worker type.
  worker_type = "G.1X"
  # Setting number of workers.
  number_of_workers = 2
  # Setting timeout in minutes.
  timeout = 10
  # Defining the Glue command.
  command {
    # Using Spark ETL.
    name = "glueetl"
    # Referring to the Glue script in S3.
    script_location = "s3://${var.script_bucket_name}/${var.glue_script_s3_key}"
    # Setting Python version.
    python_version = "3"
  }
  # Passing Glue default arguments.
  default_arguments = {
    "--job-language"               = "python"
    "--output_path"                = "s3://${var.data_bucket_name}/${var.output_prefix}/"
    "--TempDir"                    = "s3://${var.data_bucket_name}/${var.glue_temp_prefix}/"
    "--additional-python-modules"  = "Faker"
  }

  # Waiting for dependencies first.
  depends_on = [
    aws_s3_object.glue_script,
    aws_iam_role_policy_attachment.glue_full_access
  ]
}

# Creating the IAM trust policy for Lambda.
data "aws_iam_policy_document" "lambda_assume_role" {
  # Creating one statement.
  statement {
    # Allowing assume role action.
    actions = ["sts:AssumeRole"]
    # Allowing Lambda service.
    principals {
      # Setting principal type.
      type = "Service"
      # Allowing AWS Lambda.
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Creating the IAM role for Lambda.
resource "aws_iam_role" "lambda_role" {
  # Setting the role name.
  name = "${var.project_name}-${var.environment}-lambda-role"
  # Attaching the trust policy.
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# Attaching AdministratorAccess to Lambda role.
resource "aws_iam_role_policy_attachment" "lambda_full_access" {
  # Referring to the Lambda role.
  role = aws_iam_role.lambda_role.name
  # Attaching AdministratorAccess.
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}


# Packaging the Lambda script as a zip file.
data "archive_file" "lambda_zip" {
  # Setting archive type.
  type = "zip"
  # Reading the local Lambda script.
  source_file = var.lambda_script_local_path
  # Writing the zip output file.
  output_path = "${path.module}/${var.lambda_function_name}.zip"
}

# Creating the Lambda function.
resource "aws_lambda_function" "this" {
  # Setting Lambda function name.
  function_name = var.lambda_function_name
  # Referring to the Lambda IAM role.
  role = aws_iam_role.lambda_role.arn
  # Setting runtime.
  runtime = "python3.11"
  # Setting handler.
  handler = "lambda_loader.lambda_handler"
  # Referring to the zip file.
  filename = data.archive_file.lambda_zip.output_path
  # Tracking code changes.
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  # Setting timeout.
  timeout = var.lambda_timeout
  # Passing environment variables.
  environment {
    variables = {
      REDSHIFT_CLUSTER_IDENTIFIER = var.redshift_cluster_identifier
      REDSHIFT_DATABASE           = var.redshift_database
      REDSHIFT_DB_USER            = var.redshift_db_user
      REDSHIFT_IAM_ROLE_ARN       = var.redshift_role_arn
      TARGET_SCHEMA               = var.table_schema
      TARGET_TABLE                = var.table_name
    }
  }

  # Waiting for IAM policy attachments.
  depends_on = [
    aws_iam_role_policy_attachment.lambda_full_access,
    aws_iam_role_policy_attachment.lambda_basic_execution
  ]
}

