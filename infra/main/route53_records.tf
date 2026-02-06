resource "aws_route53_record" "web" {
  zone_id = aws_route53_zone.aws_subdomain.zone_id
  name    = "web"
  type    = "A"
  ttl     = 300
  records = [aws_instance.web_server.public_ip]
}

resource "aws_route53_record" "app" {
  zone_id = aws_route53_zone.aws_subdomain.zone_id
  name    = "app"
  type    = "A"
  ttl     = 300
  records = [aws_instance.app.private_ip]
}
