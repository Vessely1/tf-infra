variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "domain_root" {
  type    = string
  default = "vesselyi.pp.ua"
}

variable "subdomain_aws" {
  type    = string
  default = "aws"
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}
