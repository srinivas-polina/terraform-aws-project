# Creating the IAM trust policy for Redshift.
data "aws_iam_policy_document" "redshift_assume_role" {
  # Creating one statement.
  statement {
    # Allowing assume role action.
    actions = ["sts:AssumeRole"]

    # Allowing Redshift service.
    principals {
      # Setting the principal type.
      type = "Service"

      # Allowing Amazon Redshift.
      identifiers = ["redshift.amazonaws.com"]
    }
  }
}

# Creating the IAM role for Redshift.
resource "aws_iam_role" "redshift_role" {
  # Setting the IAM role name.
  name = "${var.project_name}-${var.environment}-redshift-role"

  # Attaching the trust policy.
  assume_role_policy = data.aws_iam_policy_document.redshift_assume_role.json
}

# Creating an IAM policy document that gives Redshift read-only access to the data bucket.
data "aws_iam_policy_document" "redshift_s3_read_access" {
  # Allowing Redshift to list the bucket.
  statement {
    # Allowing the list action.
    actions = [
      "s3:ListBucket"
    ]

    # Restricting access to the data bucket only.
    resources = [
      "arn:aws:s3:::${var.data_bucket_name}"
    ]
  }

  # Allowing Redshift to read only the Glue output files.
  statement {
    # Allowing object read access.
    actions = [
      "s3:GetObject"
    ]

    # Restricting access to the output prefix only.
    resources = [
      "arn:aws:s3:::${var.data_bucket_name}/${var.output_prefix}/*"
    ]
  }
}

# Creating the IAM policy from the policy document.
resource "aws_iam_policy" "redshift_s3_read_access" {
  # Setting the IAM policy name.
  name = "${var.project_name}-${var.environment}-redshift-s3-read-access"

  # Using the generated JSON policy.
  policy = data.aws_iam_policy_document.redshift_s3_read_access.json
}

# Attaching the S3 read policy to the Redshift role.
resource "aws_iam_role_policy_attachment" "redshift_s3_read_access_attach" {
  # Referring to the Redshift role.
  role = aws_iam_role.redshift_role.name

  # Attaching the custom S3 read policy.
  policy_arn = aws_iam_policy.redshift_s3_read_access.arn
}

# Creating the Redshift cluster.
resource "aws_redshift_cluster" "this" {
  # Setting the cluster identifier.
  cluster_identifier = var.cluster_identifier

  # Setting the database name.
  database_name = var.database_name

  # Setting the master username.
  master_username = var.admin_username

  # Setting the master password.
  master_password = var.admin_password

  # Setting the node type.
  node_type = var.node_type

  # Setting the cluster type.
  cluster_type = var.cluster_type

  # Skipping final snapshot for sandbox simplicity.
  skip_final_snapshot = true

  # Making it public for sandbox access.
  publicly_accessible = true

  # Attaching the Redshift IAM role.
  iam_roles = [aws_iam_role.redshift_role.arn]

  # Ignoring AWS-managed changes that caused modify errors before.
  lifecycle {
    ignore_changes = [
      availability_zone_relocation_enabled,
      encrypted
    ]
  }
}