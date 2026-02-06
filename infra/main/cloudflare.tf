data "cloudflare_zones" "root" {
  filter {
    name = var.domain_root
  }
}

locals {
  cloudflare_zone_id = data.cloudflare_zones.root.zones[0].id
}
