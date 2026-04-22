# I am importing json so I can print and return JSON responses.
import json

# I am importing urllib.parse so I can decode S3 object keys.
import urllib.parse

# I am importing boto3 so I can call AWS services.
import boto3

# I am importing os so I can read environment variables.
import os

# I am reading the AWS region from Lambda's default environment variable.
AWS_REGION = os.environ.get("AWS_DEFAULT_REGION", "us-east-1")

# I am reading the Redshift cluster identifier from environment variables.
REDSHIFT_CLUSTER_IDENTIFIER = os.environ["REDSHIFT_CLUSTER_IDENTIFIER"]

# I am reading the Redshift database name from environment variables.
REDSHIFT_DATABASE = os.environ["REDSHIFT_DATABASE"]

# I am reading the Redshift DB user from environment variables.
REDSHIFT_DB_USER = os.environ["REDSHIFT_DB_USER"]

# I am reading the Redshift IAM role ARN from environment variables.
REDSHIFT_IAM_ROLE_ARN = os.environ["REDSHIFT_IAM_ROLE_ARN"]

# I am reading the target schema from environment variables.
TARGET_SCHEMA = os.environ["TARGET_SCHEMA"]

# I am reading the target table from environment variables.
TARGET_TABLE = os.environ["TARGET_TABLE"]

# I am creating the Redshift Data API client.
redshift_data = boto3.client("redshift-data", region_name=AWS_REGION)

# I am defining the Lambda handler.
def lambda_handler(event, context):
    # I am printing the incoming event.
    print("Received event:", json.dumps(event))

    # I am looping through each S3 event record.
    for record in event["Records"]:
        # I am reading the bucket name.
        bucket_name = record["s3"]["bucket"]["name"]

        # I am reading the object key.
        object_key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])

        # I am skipping non-CSV files.
        if not object_key.endswith(".csv"):
            print(f"Skipping non-CSV file: {object_key}")
            continue

        # I am building the S3 path.
        s3_file_path = f"s3://{bucket_name}/{object_key}"

        # I am creating the schema SQL.
        create_schema_sql = f"create schema if not exists {TARGET_SCHEMA};"

        # I am creating the table SQL.
        create_table_sql = f"""
        create table if not exists {TARGET_SCHEMA}.{TARGET_TABLE} (
            first_name varchar(100),
            last_name varchar(100),
            email varchar(255)
        );
        """

        # I am building the COPY SQL.
        copy_sql = f"""
        copy {TARGET_SCHEMA}.{TARGET_TABLE}
        from '{s3_file_path}'
        iam_role '{REDSHIFT_IAM_ROLE_ARN}'
        format as csv
        ignoreheader 1;
        """

        # I am executing the SQL statements in Redshift.
        response = redshift_data.batch_execute_statement(
            ClusterIdentifier=REDSHIFT_CLUSTER_IDENTIFIER,
            Database=REDSHIFT_DATABASE,
            DbUser=REDSHIFT_DB_USER,
            Sqls=[create_schema_sql, create_table_sql, copy_sql]
        )

        # I am printing the Redshift response.
        print("Redshift response:", json.dumps(response, default=str))

    # I am returning a success response.
    return {
        "statusCode": 200,
        "body": json.dumps("Lambda completed successfully")
    }