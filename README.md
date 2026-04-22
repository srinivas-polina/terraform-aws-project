# Terraform AWS Data Pipeline Project

This project builds an end-to-end AWS data pipeline using **Terraform**.

The pipeline flow is:

1. Terraform creates AWS infrastructure
2. AWS Glue runs a PySpark job
3. The Glue job generates fake customer data
4. Glue writes a CSV file into Amazon S3
5. S3 triggers an AWS Lambda function
6. Lambda loads the CSV data into Amazon Redshift

---

# Table of Contents

- [What is Terraform](#what-is-terraform)
- [Why Terraform is Used](#why-terraform-is-used)
- [Benefits of Terraform](#benefits-of-terraform)
- [What This Project Does](#what-this-project-does)
- [Architecture Diagram](#architecture-diagram)
- [Project Structure](#project-structure)
- [Explanation of Each File](#explanation-of-each-file)
- [How the Pipeline Works](#how-the-pipeline-works)
- [Why Modules Are Used](#why-modules-are-used)
- [Why Root Variables and Module Variables Both Exist](#why-root-variables-and-module-variables-both-exist)
- [Terraform Commands](#terraform-commands)
- [Remote Backend](#remote-backend)
- [How to Deploy Each Environment](#how-to-deploy-each-environment)
- [Terraform Test Framework](#terraform-test-framework)
- [IAM in This Project](#iam-in-this-project)
- [Project Limitations](#project-limitations)
- [Future Improvements](#future-improvements)
- [Interview Explanation](#interview-explanation)
- [Author](#author)

---

# What is Terraform

Terraform is an **Infrastructure as Code** tool.

Infrastructure as Code means creating and managing cloud resources using code instead of manually creating resources in the AWS Console.

With Terraform, we write `.tf` files to define cloud infrastructure such as:

- S3 buckets
- IAM roles
- Glue jobs
- Lambda functions
- Redshift clusters

Terraform reads the code and creates the infrastructure automatically.

---

# Why Terraform is Used

Terraform is used because manual cloud setup has many problems:

- it takes more time
- repeated setup is difficult
- environments become inconsistent
- manual mistakes happen easily
- changes are hard to track
- recreating resources is difficult

Terraform solves these problems by making infrastructure:

- repeatable
- reusable
- version controlled
- easier to maintain
- easier to understand

---

# Benefits of Terraform

Main benefits of Terraform:

- infrastructure is written in code
- same code can be reused for dev, test, and prod
- changes can be tracked in Git
- deployments are faster
- environments stay consistent
- less manual work
- easy to review infrastructure changes before creating resources
- easy to destroy and recreate resources
- useful in DevOps, Cloud Engineering, and Data Engineering

---

# What This Project Does

This project creates an AWS data pipeline.

It provisions:

- one S3 bucket to store the Glue script
- one S3 bucket to store generated data
- IAM roles and policies
- one Glue job
- one Lambda function
- one Redshift cluster
- S3 event notification to trigger Lambda
- Lambda permission so S3 can invoke Lambda

This project also includes:

- a Glue PySpark script
- a Lambda Python script
- environment-specific configuration files
- backend configuration files for remote Terraform state
- Terraform test framework support

---
# AWS Data Pipeline with Terraform, Glue, Lambda, and Redshift

This project provisions a modular AWS data pipeline using **Terraform**. It creates the storage, compute, and warehouse layers needed to generate sample customer data, land it in Amazon S3, and automatically load it into Amazon Redshift.

The infrastructure is split into reusable Terraform modules so the project stays organized, easier to maintain, and easier to extend across environments like **dev**, **test**, and **prod**.

---

## Project Overview

This project uses Terraform as the main infrastructure-as-code tool to deploy AWS resources. The setup includes:

- **Amazon S3** for storing Glue scripts and generated CSV data
- **AWS Glue** for generating fake customer data using PySpark
- **AWS Lambda** for reacting to S3 events and loading data into Redshift
- **Amazon Redshift** as the data warehouse
- **IAM roles and policies** for service permissions
- **S3 backend configuration** for remote Terraform state management

The root Terraform module acts like the controller of the project. It does not create every resource directly. Instead, it connects child modules and wires the full pipeline together.

---

## How the Pipeline Works

### Step 1: Terraform deploys infrastructure

Terraform creates:

- S3 buckets
- IAM roles
- Glue job
- Lambda function
- Redshift cluster
- S3 event notification
- Lambda invoke permission

### Step 2: Glue script is uploaded

Terraform uploads the `glue_gen.py` script into the script bucket.

### Step 3: Glue job is created

The Glue job is configured to use the uploaded script stored in S3.

### Step 4: Glue job runs

Glue executes the PySpark job and generates fake customer data.

### Step 5: CSV file is written to S3

The generated data is written into the data bucket, for example:

```text
s3://<data-bucket>/output/customers/
```

### Step 6: S3 triggers Lambda

An S3 event notification watches for `.csv` files in the output path. When a new CSV file is created, Lambda is invoked automatically.

### Step 7: Lambda loads data into Redshift

Lambda connects to Redshift using the Redshift Data API and runs SQL statements to:

- create schema if needed
- create table if needed
- copy data from S3 into Redshift

---

## Architecture Summary

The project is separated into three main Terraform modules:

### 1. Storage Module
Responsible for creating S3 buckets.

It usually creates:

- script bucket
- data bucket

**Why these buckets are needed:**

- **Script bucket** stores the Glue PySpark script
- **Data bucket** stores generated CSV files written by Glue

### 2. Compute Module
Responsible for AWS Glue and AWS Lambda resources.

It creates:

- Glue IAM role
- Glue script upload to S3
- Glue job
- Lambda IAM role
- Lambda deployment package
- Lambda function

**Glue inside compute module:**

- creates Glue trust policy
- creates Glue IAM role
- attaches permissions
- uploads `glue_gen.py` to S3
- creates Glue job
- passes default arguments like output path and temp directory

**Lambda inside compute module:**

- creates Lambda trust policy
- creates Lambda IAM role
- attaches permissions
- packages `lambda_loader.py`
- creates Lambda function
- passes environment variables like Redshift cluster, database, schema, and table

### 3. Warehouse Module
Responsible for Redshift resources.

It usually creates:

- Redshift IAM role
- S3 read-only policy for Redshift
- Redshift cluster

**Why Redshift needs an IAM role:**

Redshift uses an IAM role to read CSV files from S3 during the `COPY` command.

**Why the S3 read policy is useful:**

Instead of giving Redshift full S3 access, this project can limit permissions to only what is needed, such as:

- `s3:ListBucket`
- `s3:GetObject`

This is a better security approach than broad access.

---

## Project Structure

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── dev.tfvars
├── test.tfvars
├── prod.tfvars
├── backend/
│   ├── dev.hcl
│   ├── test.hcl
│   └── prod.hcl
├── modules/
│   ├── storage/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── warehouse/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── scripts/
│   ├── glue_gen.py
│   └── lambda_loader.py
└── tests/
    └── main.tftest.hcl
```

---

## File-by-File Explanation

## Root Files

### `main.tf`

This is the main Terraform entry point.

It does these things:

- sets Terraform version and providers
- configures the AWS provider
- declares the S3 backend
- calls the storage module
- calls the warehouse module
- calls the compute module
- creates Lambda permission for S3 invocation
- creates S3 bucket notification to trigger Lambda

This file acts like the controller of the whole project.

### `variables.tf`

This file defines root-level input variables.

Examples include:

- AWS region
- project name
- environment name
- bucket names
- Glue job name
- Lambda function name
- Redshift cluster details
- schema and table names

These values are passed from:

- `dev.tfvars`
- `test.tfvars`
- `prod.tfvars`

### `outputs.tf`

This file returns useful values after deployment.

Examples:

- script bucket name
- data bucket name
- Glue job name
- Lambda function name
- Redshift cluster identifier

Outputs help you quickly see what Terraform created.

### `dev.tfvars`

Contains values for the dev environment.

Examples:

- dev bucket names
- dev Glue job name
- dev Lambda function name
- dev Redshift cluster identifier

### `test.tfvars`

Contains values for the test environment.

This environment is typically used for validation and testing.

### `prod.tfvars`

Contains values for the prod environment.

This environment is typically used for production deployment.

---

## Backend Files

### `backend/dev.hcl`

Defines the remote Terraform backend state location for dev.

Example:

- S3 bucket for Terraform state
- key path like `env/dev/terraform.tfstate`

### `backend/test.hcl`

Defines the remote Terraform backend state location for test.

### `backend/prod.hcl`

Defines the remote Terraform backend state location for prod.

These files are important because each environment should have its own separate Terraform state file.

Example:

- `dev` → `env/dev/terraform.tfstate`
- `test` → `env/test/terraform.tfstate`
- `prod` → `env/prod/terraform.tfstate`

---

## Module Files

### `modules/storage/main.tf`

This file creates S3 buckets.

Usually it creates:

- script bucket
- data bucket

### `modules/storage/variables.tf`

This file defines variables for the storage module.

Examples:

- project name
- environment
- bucket names
- force destroy flag

### `modules/storage/outputs.tf`

This file returns outputs from the storage module.

Examples:

- data bucket name
- script bucket name
- data bucket ARN
- data bucket ID

These outputs are used by other modules.

### `modules/warehouse/main.tf`

This file creates the warehouse part of the project.

Usually it creates:

- Redshift IAM role
- S3 read-only policy for Redshift
- Redshift cluster

### `modules/warehouse/variables.tf`

This file defines warehouse module variables.

Examples:

- cluster identifier
- database name
- admin username
- admin password
- node type
- cluster type
- data bucket name
- output prefix

### `modules/warehouse/outputs.tf`

This file returns values from the warehouse module.

Examples:

- cluster identifier
- cluster endpoint
- cluster port
- Redshift IAM role ARN

### `modules/compute/main.tf`

This is the compute layer of the project.

It creates:

- Glue IAM role
- Glue script upload to S3
- Glue job
- Lambda IAM role
- Lambda zip package
- Lambda function

### `modules/compute/variables.tf`

This file defines compute module input variables.

Examples:

- Glue script path
- Lambda script path
- Glue and Lambda names
- bucket names
- Redshift details
- schema and table names

### `modules/compute/outputs.tf`

This file returns:

- Glue job name
- Lambda function name
- Lambda function ARN

---

## Script Files

### `scripts/glue_gen.py`

This is the AWS Glue PySpark script.

What it does:

- initializes Glue and Spark context
- generates fake customer data using Faker
- creates a Spark DataFrame
- writes CSV output into S3

Columns created:

- `first_name`
- `last_name`
- `email`

**Why this script is useful:**

It generates sample data so the pipeline can be tested end to end.

### `scripts/lambda_loader.py`

This is the Lambda Python script.

What it does:

- receives S3 object creation event
- reads bucket name and file name
- skips non-CSV files
- builds S3 path
- connects to Redshift Data API
- creates schema if not exists
- creates table if not exists
- runs `COPY` command to load data from S3 into Redshift

**Important note:**

This script does not create the Redshift database itself. The database is created when Terraform provisions the Redshift cluster.

The Lambda script automatically handles:

- schema creation
- table creation
- data loading

---

## Test Files

### `tests/main.tftest.hcl`

This file is used by the Terraform native testing framework.

It is used to test:

- module wiring
- variable flow
- output correctness
- Terraform plan behavior

It is useful before doing a real deployment.

---

## Why Modules Are Used

Modules are used to split the project into smaller reusable parts.

This project uses modules for:

- storage
- compute
- warehouse

### Benefits of modules

- code is more organized
- easier to understand
- easier to maintain
- easier to reuse
- root module stays cleaner

---

## Why Root Variables and Module Variables Both Exist

### Root variables

These are inputs for the whole project.

Examples:

- `aws_region`
- `project_name`
- `environment`

### Module variables

These are inputs needed by each child module.

Examples:

- storage module needs bucket names
- compute module needs script paths and Redshift values
- warehouse module needs cluster details

### Are both needed?

Yes. This is a common Terraform design.

The root module receives higher-level values, then passes them into child modules.

---

## Terraform Commands

### Initialize Terraform

```bash
terraform init
```

Downloads providers and initializes the Terraform working directory.

### Format code

```bash
terraform fmt
```

Formats Terraform files automatically.

### Validate code

```bash
terraform validate
```

Checks Terraform syntax and configuration validity.

### Preview changes

```bash
terraform plan -var-file="test.tfvars"
```

Shows what Terraform will create, update, or destroy.

### Apply changes

```bash
terraform apply -var-file="test.tfvars"
```

Creates or updates infrastructure.

### Destroy resources

```bash
terraform destroy -var-file="test.tfvars"
```

Deletes the resources managed by Terraform.

### Show outputs

```bash
terraform output
```

Displays values defined in `outputs.tf`.

### Show resources in state

```bash
terraform state list
```

Displays resources currently tracked in Terraform state.

### Pull remote state

```bash
terraform state pull
```

Pulls remote state content, which is useful for backup or inspection.

### Run Terraform tests

```bash
terraform test
```

Runs native Terraform tests.

---

## Remote Backend

This project uses an S3 backend for remote Terraform state.

### Why remote backend is useful

- state is not only on local machine
- safer for multiple environments
- better for team usage
- easier to manage
- more realistic for production

**Important note:**

The block below only declares that the S3 backend will be used:

```hcl
backend "s3" {}
```

It does **not** create the backend bucket automatically.

The backend bucket must already exist before running Terraform.

---

## How to Deploy Each Environment

### Test

```bash
terraform init -reconfigure -backend-config="backend/test.hcl"
terraform plan -var-file="test.tfvars"
terraform apply -var-file="test.tfvars"
```

### Dev

```bash
terraform init -reconfigure -backend-config="backend/dev.hcl"
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

### Prod

```bash
terraform init -reconfigure -backend-config="backend/prod.hcl"
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

**Important note:**

Always switch backend before applying a different environment.

If you use the same state for different environments, Terraform may try to replace one environment with another.

---

## Terraform Test Framework

Terraform provides a native testing framework through:

```bash
terraform test
```

### Why it is useful

It helps test:

- variable flow
- output values
- module wiring
- Terraform plan logic

A plan test is a good beginner-friendly first step because:

- it does not create real resources
- it validates Terraform logic
- it helps catch wiring mistakes early

---

## IAM in This Project

This project uses IAM roles for:

- Glue
- Lambda
- Redshift

### Why IAM is needed

AWS services need permissions to access other services.

Examples:

- Glue needs access to S3
- Lambda needs CloudWatch Logs and Redshift Data API permissions
- Redshift needs S3 read access for the `COPY` command

**Current note:**

In a sandbox or learning setup, broader IAM policies may be used temporarily for simplicity.

In real projects, least-privilege policies should be applied.

---

## Project Limitations

This project is mainly built for learning and sandbox usage.

Because of that, some things are simplified:

- some IAM policies may be broader than production usage
- Redshift may be publicly accessible for easier testing
- password may come from `tfvars` in a learning environment
- advanced networking and security are simplified

---

## Future Improvements

Possible future improvements include:

- use Secrets Manager for database password
- replace broad IAM access with least-privilege policies
- add CloudWatch alarms
- add CI/CD pipeline
- add VPC and subnet improvements
- add private networking
- add data validation checks
- add timestamp-based S3 output folders
- add more Terraform tests
- add Terratest
- add Athena or Glue Catalog integration

---

## Interview Explanation

You can explain this project like this:

> I built a modular AWS data pipeline using Terraform. The root Terraform module orchestrates storage, compute, and warehouse modules. The storage module creates S3 buckets, the compute module deploys AWS Glue and AWS Lambda, and the warehouse module provisions Amazon Redshift. Glue runs a PySpark script that generates fake customer data and writes CSV files into S3. S3 object creation triggers Lambda, which then loads the CSV data into Redshift using the Redshift Data API and a COPY command. I also used separate `tfvars` files and separate backend configurations for dev, test, and prod environments.

---

## Key Takeaways

- Terraform is used to provision the full AWS data pipeline
- the root module orchestrates child modules instead of creating everything directly
- Glue generates sample CSV data and stores it in S3
- S3 events trigger Lambda automatically
- Lambda loads data into Redshift using the Redshift Data API
- separate backend and `tfvars` files keep environments isolated
- modular Terraform design makes the project easier to manage and extend
