variable "aws_region" {
  description = "Default AWS Region"
  type        = string
}

variable "project_name" {
  description = "Project name for tagging resources"
  type        = string
}

variable "custom_domain" {
  description = "Domain name for CloudFront"
  type        = string
}

variable "lambda_runtime" {
  description = "Node.js runtime version"
  type        = string
}