resource "aws_db_subnet_group" "this" {
  name       = "${local.name}-db-subnet-group"
  subnet_ids = aws_subnet.db[*].id
  tags       = { Name = "${local.name}-db-subnet-group" }
}

resource "aws_db_instance" "this" {
  identifier     = "${local.name}-mysql"
  engine         = "mysql"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  allocated_storage     = var.db_allocated_storage
  max_allocated_storage = var.db_allocated_storage * 3 # storage autoscaling cap
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db.result
  port     = 3306

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = var.db_multi_az

  backup_retention_period = 7
  backup_window           = "18:00-18:30" # UTC -> 23:30 IST
  maintenance_window      = "Mon:19:00-Mon:19:30"

  skip_final_snapshot        = true  # set false in real prod
  deletion_protection        = false # set true in real prod
  apply_immediately          = true
  auto_minor_version_upgrade = true

  performance_insights_enabled = false

  tags = { Name = "${local.name}-mysql" }
}
