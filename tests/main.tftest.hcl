run "plan_test_environment" {
  command = plan

  variables {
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
    lambda_timeout           = 60
    namespace_name           = "customer-warehouse-test"
    workgroup_name           = "customer-warehouse-test-wg"
    database_name            = "analytics"
    admin_username           = "adminuser"
    base_capacity            = 32
    table_schema             = "public"
    table_name               = "customers"
  }

  assert {
    condition     = output.glue_job_name == "customer-generator-test"
    error_message = "Glue job name is not correct."
  }

  assert {
    condition     = output.lambda_function_name == "redshift-loader-test"
    error_message = "Lambda function name is not correct."
  }

  assert {
    condition     = output.data_bucket_name == "terraform-data-pipeline-test-data-srinivas-001"
    error_message = "Data bucket name is not correct."
  }

  assert {
    condition     = output.redshift_workgroup_name == "customer-warehouse-test-wg"
    error_message = "Redshift workgroup name is not correct."
  }
}