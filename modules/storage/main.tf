# Creating the S3 bucket for Glue scripts.
resource "aws_s3_bucket" "script_bucket" {
  bucket        = var.script_bucket_name
  force_destroy = var.force_destroy

  tags = {
    Name        = "${var.project_name}-${var.environment}-script-bucket"
    Environment = var.environment
  }
}

# Creating the S3 bucket for Glue output files.
resource "aws_s3_bucket" "data_bucket" {
  bucket        = var.data_bucket_name
  force_destroy = var.force_destroy

  tags = {
    Name        = "${var.project_name}-${var.environment}-data-bucket"
    Environment = var.environment
  }
}