import sys
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from faker import Faker
from pyspark.sql.types import StructType, StructField, StringType
from pyspark.sql import Row
args = getResolvedOptions(sys.argv, ['JOB_NAME', 'output_path'])
sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args['JOB_NAME'], args)

fake = Faker()

def generate_fake_customer():
    return Row(
        first_name=fake.first_name(),
        last_name=fake.last_name(),
        email=fake.email()
    )

num_records = 1000

fake_data_list = [generate_fake_customer() for _ in range(num_records)]

schema = StructType([
    StructField("first_name", StringType(), True),
    StructField("last_name", StringType(), True),
    StructField("email", StringType(), True)
])

df = spark.createDataFrame(fake_data_list, schema)

# I am reading the output S3 path passed from the Glue job arguments.
output_uri = args['output_path']


df.coalesce(1).write \
    .mode("overwrite") \
    .option("header", "true") \
    .csv(output_uri)

print(f"Successfully generated {num_records} records to {output_uri}")

job.commit()
