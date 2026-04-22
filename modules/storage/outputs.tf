# Outputting the script bucket name.
output "script_bucket_name" {
  value = aws_s3_bucket.script_bucket.bucket
}

# Outputting the script bucket ARN.
output "script_bucket_arn" {
  value = aws_s3_bucket.script_bucket.arn
}

# Outputting the script bucket ID.
output "script_bucket_id" {
  value = aws_s3_bucket.script_bucket.id
}

# Outputting the data bucket name.
output "data_bucket_name" {
  value = aws_s3_bucket.data_bucket.bucket
}

# Outputting the data bucket ARN.
output "data_bucket_arn" {
  value = aws_s3_bucket.data_bucket.arn
}

# Outputting the data bucket ID.
output "data_bucket_id" {
  value = aws_s3_bucket.data_bucket.id
}