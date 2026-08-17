output "state_bucket_name" {
  description = "Name of the S3 bucket holding Terraform state for all roots"
  value       = aws_s3_bucket.state.id
}
