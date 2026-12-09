output "vpc_id" {
  description = "ID of the Nagios monitoring VPC"
  value       = aws_vpc.main.id
}

output "nagios_instance_id" {
  description = "EC2 instance ID of the Nagios server"
  value       = aws_instance.nagios.id
}

output "nagios_public_ip" {
  description = "Public IPv4 address of the Nagios server"
  value       = aws_instance.nagios.public_ip
}

output "nagios_private_ip" {
  description = "Private IPv4 address of the Nagios server"
  value       = aws_instance.nagios.private_ip
}

output "target_instance_id" {
  description = "EC2 instance ID of the monitored host"
  value       = aws_instance.target.id
}

output "target_public_ip" {
  description = "Public IPv4 address of the monitored host"
  value       = aws_instance.target.public_ip
}

output "target_private_ip" {
  description = "Private IPv4 address of the monitored host"
  value       = aws_instance.target.private_ip
}

output "nagios_dashboard_url" {
  description = "Nagios dashboard URL"
  value       = "http://${aws_instance.nagios.public_ip}/nagios"
}