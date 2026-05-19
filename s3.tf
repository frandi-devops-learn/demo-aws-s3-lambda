# ============================================================
# PHOTO STORE BUCKET (Secure & Private)
# ============================================================
resource "aws_s3_bucket" "photo_store" {
  provider = aws.primary
  bucket   = "${var.project_name}-store-${random_id.bucket_suffix.hex}"

  force_destroy = true
}

resource "aws_s3_bucket_cors_configuration" "photo_store_cors" {
  provider = aws.primary
  bucket   = aws_s3_bucket.photo_store.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["PUT", "POST", "GET"]
    allowed_origins = local.allowed_origins
    max_age_seconds = 3000
  }
}

resource "aws_s3_bucket_public_access_block" "photo_store_block" {
  provider = aws.primary
  bucket   = aws_s3_bucket.photo_store.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ============================================================
# WEBSITE BUCKET (Public Static Web Hosting)
# ============================================================
resource "aws_s3_bucket" "website" {
  provider = aws.primary
  bucket   = var.custom_domain

  force_destroy = true
}

# Enables the Static Website Hosting feature on the bucket
resource "aws_s3_bucket_website_configuration" "website" {
  provider = aws.primary
  bucket   = aws_s3_bucket.website.id

  index_document {
    suffix = "index.html"
  }
}

# CRITICAL: We open public access blocks specifically so Cloudflare/Internet can see it
resource "aws_s3_bucket_public_access_block" "website_block" {
  provider = aws.primary
  bucket   = aws_s3_bucket.website.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Direct public read bucket policy replacing the old CloudFront OAC restrictions
resource "aws_s3_bucket_policy" "website_policy" {
  provider   = aws.primary
  bucket     = aws_s3_bucket.website.id
  depends_on = [aws_s3_bucket_public_access_block.website_block]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website.arn}/*"
      }
    ]
  })
}