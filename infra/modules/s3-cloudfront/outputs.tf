output "bucket_name" {
  value       = aws_s3_bucket.site.bucket
  description = "S3 bucket name"
}

output "distribution_id" {
  value       = aws_cloudfront_distribution.this.id
  description = "CloudFront distribution ID"
}

output "distribution_domain_name" {
  value       = aws_cloudfront_distribution.this.domain_name
  description = "CloudFront domain name"
}


