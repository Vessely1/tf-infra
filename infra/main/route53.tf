locals {
  aws_zone_fqdn = "${var.subdomain_aws}.${var.domain_root}" # aws.vesselyi.pp.ua
}

resource "aws_route53_zone" "aws_subdomain" {
  name = local.aws_zone_fqdn
}

resource "cloudflare_record" "aws_ns" {
  for_each = toset(aws_route53_zone.aws_subdomain.name_servers)

  zone_id = local.cloudflare_zone_id
  type    = "NS"
  name    = var.subdomain_aws # "aws"
  content = each.value
  ttl     = 300
}
