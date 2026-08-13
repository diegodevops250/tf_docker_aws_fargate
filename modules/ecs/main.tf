# Cluster ECS, servicios Fargate

# -----------------------------------------
# IAM Roles & Policies
# -----------------------------------------

resource "aws_iam_role" "task_role" {
  name = "${var.project}-${var.env}-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume_role.json
}

resource "aws_iam_policy" "task_secrets_policy" {
  name = "${var.project}-${var.env}-task-secrets-policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = var.db_secret_arn != "" ? var.db_secret_arn : "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "task_secrets_attach" {
  role       = aws_iam_role.task_role.name
  policy_arn = aws_iam_policy.task_secrets_policy.arn
}

# Pasar secrets al contenedor (container_definitions)
secrets = [
  { name = "DB_USERNAME", valueFrom = "${var.db_secret_arn}:username::" },
  { name = "DB_PASSWORD", valueFrom = "${var.db_secret_arn}:password::" },
  { name = "DB_NAME",     valueFrom = "${var.db_secret_arn}:dbname::" },
  { name = "DB_ENGINE",   valueFrom = "${var.db_secret_arn}:engine::" }
]

# Regla SG: permitir tráfico ECS → RDS
resource "aws_security_group_rule" "ecs_to_rds" {
  type                     = "ingress"
  from_port                = var.db_engine == "mysql" ? 3306 : 5432
  to_port                  = var.db_engine == "mysql" ? 3306 : 5432
  protocol                 = "tcp"
  security_group_id        = var.db_security_group_id   # RDS SG
  source_security_group_id = module.vpc.ecs_sg_id       # ECS SG from VPC module
  description              = "Allow ECS tasks to connect to RDS"
}
