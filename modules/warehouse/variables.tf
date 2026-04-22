# Defining the project name variable.
variable "project_name" {
  # Setting the type as string.
  type = string
}

# Defining the environment name variable.
variable "environment" {
  # Setting the type as string.
  type = string
}

# Defining the Redshift cluster identifier.
variable "cluster_identifier" {
  # Setting the type as string.
  type = string
}

# Defining the Redshift database name.
variable "database_name" {
  # Setting the type as string.
  type = string
}

# Defining the Redshift admin username.
variable "admin_username" {
  # Setting the type as string.
  type = string
}

# Defining the Redshift admin password.
variable "admin_password" {
  # Setting the type as string.
  type      = string
  sensitive = true
}

# Defining the Redshift node type.
variable "node_type" {
  # Setting the type as string.
  type = string
}

# Defining the Redshift cluster type.
variable "cluster_type" {
  # Setting the type as string.
  type = string
}

# Defining the S3 data bucket name.
variable "data_bucket_name" {
  type = string
}

# Defining the output prefix in the data bucket.
variable "output_prefix" {
  type = string
}