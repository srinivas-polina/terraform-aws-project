# Outputting the Redshift cluster identifier.
output "cluster_identifier" {
  # Returning the cluster identifier.
  value = aws_redshift_cluster.this.cluster_identifier
}

# Outputting the Redshift endpoint address.
output "cluster_endpoint" {
  # Returning the endpoint address.
  value = aws_redshift_cluster.this.endpoint
}

# Outputting the Redshift port.
output "cluster_port" {
  # Returning the cluster port.
  value = aws_redshift_cluster.this.port
}

# Outputting the Redshift IAM role ARN.
output "redshift_role_arn" {
  # Returning the Redshift IAM role ARN.
  value = aws_iam_role.redshift_role.arn
}