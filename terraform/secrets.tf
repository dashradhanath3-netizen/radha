resource "random_password" "db" {
  length  = 24
  special = false # avoid chars that complicate connection strings
}

resource "aws_secretsmanager_secret" "db" {
  name        = "${local.name}/db/credentials"
  description = "RDS MySQL credentials for ${local.name}"
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db.result
    dbname   = var.db_name
    host     = aws_db_instance.this.address
    port     = 3306
  })
}
