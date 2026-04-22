# Outputting the Glue job name.
output "glue_job_name" {
  value = module.compute.glue_job_name
}

# Outputting the Lambda function name.
output "lambda_function_name" {
  value = module.compute.lambda_function_name
}

# Outputting the data bucket name.
output "data_bucket_name" {
  value = module.storage.data_bucket_name
}

# Outputting the script bucket name.
output "script_bucket_name" {
  value = module.storage.script_bucket_name
}

# Outputting the Redshift cluster identifier.
output "redshift_cluster_identifier" {
  value = module.warehouse.cluster_identifier
}