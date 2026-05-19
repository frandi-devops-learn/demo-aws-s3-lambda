# The core execution role for AWS Lambda
resource "aws_iam_role" "lambda_role" {
  provider = aws.primary
  name     = "${var.project_name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Custom granular policy allowing uploads to the Photo Store bucket
resource "aws_iam_policy" "lambda_s3_policy" {
  provider = aws.primary
  name     = "${var.project_name}-s3-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.photo_store.arn}/*"
      }
    ]
  })
}

# Bind custom S3 access policy to the Lambda Execution Role
resource "aws_iam_role_policy_attachment" "lambda_s3_attach" {
  provider   = aws.primary
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
}

# Bind AWS Managed base policy to grant CloudWatch logging capabilities
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  provider   = aws.primary
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}