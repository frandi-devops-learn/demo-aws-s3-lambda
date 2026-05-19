locals {
  custom_domain_url = "https://${var.custom_domain}"

  allowed_origins = [
    local.custom_domain_url,
  ]
}