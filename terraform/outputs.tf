output "alb_dns_name" {
  description = "Public URL of the application"
  value       = "http://${aws_lb.this.dns_name}"
}

output "ecr_repository_url" {
  description = "Push images here"
  value       = aws_ecr_repository.app.repository_url
}

output "asg_name" {
  description = "Auto Scaling Group name (used by Jenkins for instance refresh)"
  value       = aws_autoscaling_group.app.name
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint (private)"
  value       = aws_db_instance.this.address
}

output "db_secret_arn" {
  description = "Secrets Manager ARN holding DB credentials"
  value       = aws_secretsmanager_secret.db.arn
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "vpc_id" {
  value = aws_vpc.this.id
}
