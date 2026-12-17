output "state_bucket_name" {
  description = "S3 bucket used for remote Terraform state."
  value       = aws_s3_bucket.terraform_state.bucket
}

output "backend_configuration" {
  description = "Backend settings to use in the networking, security, compute, and database Terraform roots."
  value = {
    bucket       = aws_s3_bucket.terraform_state.bucket
    region       = var.aws_region
    encrypt      = true
    use_lockfile = true
  }
}
