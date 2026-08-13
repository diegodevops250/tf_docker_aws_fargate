# Data Bases
data "aws_caller_identity" "current" {}

locals {
  # convierte a minúsculas y reemplaza los caracteres más comunes problemáticos
  safe_project = lower(replace(replace(replace(var.project, " ", "-"), "_", "-"), "/", "-"))
  safe_env     = lower(replace(replace(replace(var.env, " ", "-"), "_", "-"), "/", "-"))
}

resource "random_password" "db_pass" {
  length  = 20
  upper   = true
  lower   = true
  numeric = true
  special = true
}

resource "aws_db_subnet_group" "this" {
  name       = "${local.safe_project}-${local.safe_env}-db-subnet"
  subnet_ids = var.private_subnets
  tags = {
    name       = "${local.safe_project}-${local.safe_env}-db-subnet"
    Project = var.project
    Env     = var.env
  }
}

resource "aws_security_group" "rds_sg" {
  name   = "pg-${local.safe_project}-${local.safe_env}"
  description = "Allow DB access from ECS tasks"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project}-${var.env}-rds-sg" }
}

resource "aws_secretsmanager_secret" "db_secret" {
  name        = "${var.project}-${var.env}-db-credentials"
  description = "DB credentials for ${var.project}-${var.env}"
  tags = { Project = var.project, Env = var.env }
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id     = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_pass.result
    engine   = var.db_engine
    dbname   = var.db_name
  })
}

resource "aws_db_parameter_group" "this" {
  name   = "pg-${local.safe_project}-${local.safe_env}"
  family = var.db_engine == "postgres" ? "postgres13" : "mysql8.0"
  description = "Parameter group for ${var.project}-${var.env}"
}

resource "aws_db_instance" "this" {
  identifier = "${local.safe_project}-${local.safe_env}-db"
  engine                  = var.db_engine
  instance_class          = var.db_instance_class
  db_name                    = var.db_name
  username                = var.db_username
  password                = random_password.db_pass.result
  allocated_storage       = var.db_allocated_storage
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_days
  publicly_accessible     = var.publicly_accessible
  storage_encrypted       = var.storage_encrypted
  parameter_group_name    = aws_db_parameter_group.this.name
  skip_final_snapshot     = true

  tags = {
    Name    = "${var.project}-${var.env}-rds"
    Project = var.project
    Env     = var.env
  }
}
