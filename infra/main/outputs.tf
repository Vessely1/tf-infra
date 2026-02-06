output "web_dns" {
  value = aws_route53_record.web.fqdn
}

output "web_public_ip" {
  value = aws_instance.web_server.public_ip
}

output "app_dns" {
  value = aws_route53_record.app.fqdn
}

output "app_private_ip" {
  value = aws_instance.app.private_ip
}
