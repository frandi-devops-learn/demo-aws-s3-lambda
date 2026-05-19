terraform {
  backend "s3" {
    region  = "ap-southeast-1"
    bucket  = "demo-photo-upload-terraform"
    key     = "demo-photo-upload/terraform.tfstate"
    encrypt = true
  }
}