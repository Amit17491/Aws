output "alb_dns_name" {
  value = aws_lb.this.dns_name
}
output "rds_endpoint" {
  value = var.enable_rds ? aws_db_instance.this[0].endpoint : null
}
