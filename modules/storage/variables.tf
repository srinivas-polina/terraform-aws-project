# Defining the project name variable.
variable "project_name" {
  type = string
}

# Defining the environment name variable.
variable "environment" {
  type = string
}

# Defining the script bucket name variable.
variable "script_bucket_name" {
  type = string
}

# Defining the data bucket name variable.
variable "data_bucket_name" {
  type = string
}

# Defining the force destroy variable.
variable "force_destroy" {
  type    = bool
  default = true
}
