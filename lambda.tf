# Dynamically packages the local file script into a deployable zip artifact
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/index.js"
  output_path = "${path.module}/lambda/lambda_function.zip"
}

# Provisions the core compute engine resource
resource "aws_lambda_function" "upload_handler" {
  provider         = aws.primary
  function_name    = "${var.project_name}-upload-handler"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = var.lambda_runtime
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 10
  memory_size      = 256

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.photo_store.bucket
    }
  }

  depends_on = [aws_iam_role_policy_attachment.lambda_basic_execution]
}

# Exposes an HTTP microservice route mapping directly to the function
resource "aws_lambda_function_url" "upload_url" {
  provider           = aws.primary
  function_name      = aws_lambda_function.upload_handler.function_name
  authorization_type = "NONE"

  cors {
    allow_credentials = false
    allow_headers     = ["content-type"]
    allow_methods     = ["POST"]
    allow_origins     = local.allowed_origins
    max_age           = 3000
  }
}

# CRITICAL FIX: Explicitly permits anonymous web calls to invoke the backend endpoint URL
resource "aws_lambda_permission" "allow_public_url_access" {
  provider               = aws.primary
  statement_id           = "FunctionURLAllowPublicAccess"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.upload_handler.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}