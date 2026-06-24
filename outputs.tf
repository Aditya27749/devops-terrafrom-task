output "frontend_public_ip" {
  description = "The public IP of the frontend instance"
  value       = aws_instance.frontend.public_ip
}

output "frontend_website_url" {
  description = "The URL to access the frontend website"
  value       = "http://${aws_instance.frontend.public_ip}"
}

output "backend_private_ip" {
  description = "The private IP of the backend instance (MongoDB)"
  value       = aws_instance.backend.private_ip
}
