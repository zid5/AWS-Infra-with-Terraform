output "instance_ip" {
  value = aws_instance.ecommerce_server.public_ip
}

output "http_url" {
  value = "http://${aws_instance.ecommerce_server.public_ip}"
}

