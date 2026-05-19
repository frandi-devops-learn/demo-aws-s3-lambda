locals {
  # We stick to standard string replacement to completely sidestep 
  # Terraform / JavaScript template literal syntax clashes
  index_html_content = replace(
    file("${path.module}/website/index.html"), 
    "__LAMBDA_URL__", 
    aws_lambda_function_url.upload_url.function_url
  )
}

# Uploads the compiled frontend index landing page mapping to S3
resource "aws_s3_object" "website_index" {
  provider      = aws.primary
  bucket        = aws_s3_bucket.website.id
  key           = "index.html"
  content       = local.index_html_content
  content_type  = "text/html"
  etag          = md5(local.index_html_content)
  cache_control = "no-cache, no-store, must-revalidate"
}

# Safely deploys structural supplemental static assets (CSS, JS, Images) if added
resource "aws_s3_object" "website_assets" {
  provider = aws.primary
  
  # CRITICAL FIX: Conditional filtering safely prevents this loop 
  # from tracking and accidentally overwriting your dynamic index.html
  for_each = {
    for asset in fileset("${path.module}/website", "**/*") : asset => asset if asset != "index.html"
  }

  bucket        = aws_s3_bucket.website.id
  key           = each.value
  source        = "${path.module}/website/${each.value}"
  etag          = filemd5("${path.module}/website/${each.value}")
  cache_control = "public, max-age=31536000, immutable"
  
  content_type = lookup({
    "css"  = "text/css",
    "js"   = "application/javascript",
    "png"  = "image/png",
    "jpg"  = "image/jpeg",
    "jpeg" = "image/jpeg",
    "svg"  = "image/svg+xml"
  }, element(split(".", each.value), length(split(".", each.value)) - 1), "application/octet-stream")
}