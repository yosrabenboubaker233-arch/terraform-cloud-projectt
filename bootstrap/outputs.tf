output "state_bucket_name" {
  description = "Nom du bucket du backend, à reporter dans environments/*/backend.tf."
  value       = aws_s3_bucket.state.bucket
}
