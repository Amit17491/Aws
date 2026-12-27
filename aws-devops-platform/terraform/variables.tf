variable "region" {
  type    = string
  default = "ap-south-1"
}
variable "name" {
  type    = string
  default = "adp"
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "asg_min" {
  type    = number
  default = 1
}
variable "asg_max" {
  type    = number
  default = 2
}
variable "docker_image" {
  description = "Image the instances run (build and push app/ first)"
  type        = string
  default     = "ghcr.io/<your-github-user>/demo-app:latest"
}
variable "enable_rds" {
  description = "Create a small RDS instance (costs money, destroy after use)"
  type        = bool
  default     = false
}
variable "db_password" {
  type      = string
  sensitive = true
  default   = null
}
variable "route53_zone_id" {
  description = "Optional hosted zone ID; empty skips the DNS record"
  type        = string
  default     = ""
}
variable "record_name" {
  type    = string
  default = "demo.example.com"
}
