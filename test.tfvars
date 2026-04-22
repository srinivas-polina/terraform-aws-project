aws_region               = "us-east-1"
project_name             = "terraform-data-pipeline"
environment              = "test"
script_bucket_name       = "terraform-data-pipeline-test-script-srinivas-001"
data_bucket_name         = "terraform-data-pipeline-test-data-srinivas-001"
force_destroy            = true
glue_script_local_path   = "scripts/glue_gen.py"
glue_script_s3_key       = "glue/glue_gen.py"
output_prefix            = "output/customers"
glue_temp_prefix         = "tmp/glue"
glue_job_name            = "customer-generator-test"
lambda_script_local_path = "scripts/lambda_loader.py"
lambda_function_name     = "redshift-loader-test"

lambda_timeout = 60

cluster_identifier = "customer-warehouse-test"
database_name      = "analytics"
admin_username     = "adminuser"
admin_password     = "TempPassword123!"
node_type          = "ra3.large"
cluster_type       = "single-node"

table_schema = "public"
table_name   = "customers"