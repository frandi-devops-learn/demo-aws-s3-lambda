output "website_url" {
  description = "Target Custom Domain URL Address"
  value       = "https://${var.custom_domain}"
}

output "s3_website_endpoint" {
  description = "Raw AWS static hosting web target for DNS matching"
  value       = aws_s3_bucket_website_configuration.website.website_endpoint
}

output "photo_bucket_name" {
  description = "Target secure S3 storage bucket name"
  value       = aws_s3_bucket.photo_store.id
}

output "lambda_function_url" {
  description = "Active live Lambda microservice routing API URL"
  value       = aws_lambda_function_url.upload_url.function_url
}

output "cloudflare_setup_instructions" {
  description = "Tailored deployment step configurations for Cloudflare UI"
  value       = <<-EOT

    CLOUDFLARE ROUTING CONFIGURATION
    ================================

    1. Set up SSL/TLS Security Strategy:
       - Navigate to Cloudflare Dashboard -> SSL/TLS options.
       - Select "Flexible" mode. 
       (Mandatory because AWS S3 raw endpoints natively deliver assets via HTTP channels).

    2. Provision DNS Routing Maps:
       - Type: CNAME
       - Name: ${var.custom_domain} (Use '@' for the apex root or input your standard sub-domain string)
       - Target: ${aws_s3_bucket_website_configuration.website.website_endpoint}
       - Proxy Status: Proxied (Keep the Orange Cloud active to gain free SSL encryption and global caching benefits)

  EOT
}