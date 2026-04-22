# Outputting the Glue job name.
output "glue_job_name" {
  # Returning the Glue job name.
  value = aws_glue_job.this.name
}

# Outputting the Lambda function name.
output "lambda_function_name" {
  # Returning the Lambda function name.
  value = aws_lambda_function.this.function_name
}

# Outputting the Lambda function ARN.
output "lambda_function_arn" {
  # Returning the Lambda function ARN.
  value = aws_lambda_function.this.arn
}