variable "aws_region" {
  description = "aws region for the monitorning infrastructure"
  type        = string
  default     = "ap-south-1"
}
variable "environment" {
  description = "deployment environment"
  type        = string
}
variable "my_ip" {
  description = "ip of my machine"
  type        = string
}
variable "instance_type" {
  description = "instance types of the ec2 instances"
  type        = string
  default     = "t3.micro"
}
variable "vpc_cidr" {
  description = "CIDR block of the monitorning VPC"
  type        = string
  default     = "10.20.0.0/16"
}
variable "public_key_path" {
  description = "path of public key for ssh"
  type        = string
}
variable "project_name" {
  description = "project name"
  type        = string
  default     = "terraform-nagios"
}