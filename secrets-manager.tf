# ========================================
# AWS SECRETS MANAGER
# ========================================

# Random password for RDS MySQL
resource "random_password" "mysql_password" {
  length  = 16
  special = true
}

# Random password for Redis
resource "random_password" "redis_password" {
  length  = 16
  special = true
}

# Random password for Grafana
resource "random_password" "grafana_password" {
  length  = 16
  special = true
}

# Random password for ArgoCD
resource "random_password" "argocd_password" {
  length  = 16
  special = true
}

# MySQL Database Secret
resource "aws_secretsmanager_secret" "mysql_credentials" {
  count = 1  # Set to 0 to disable

  name                    = "${var.environment}-mysql-credentials"
  description             = "MySQL database credentials for ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.environment}-mysql-credentials"
    Environment = var.environment
    Service     = "RDS"
  }
}

resource "aws_secretsmanager_secret_version" "mysql_credentials" {
  count = length(aws_secretsmanager_secret.mysql_credentials)

  secret_id = aws_secretsmanager_secret.mysql_credentials[0].id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.mysql_password.result
    engine   = "mysql"
    host     = "mysql-host-placeholder"  # Will be updated when RDS is enabled
    port     = 3306
    dbname   = "mydb"
  })
}

# Redis Cache Secret
resource "aws_secretsmanager_secret" "redis_credentials" {
  count = 1  # Set to 0 to disable

  name                    = "${var.environment}-redis-credentials"
  description             = "Redis cache credentials for ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.environment}-redis-credentials"
    Environment = var.environment
    Service     = "ElastiCache"
  }
}

resource "aws_secretsmanager_secret_version" "redis_credentials" {
  count = length(aws_secretsmanager_secret.redis_credentials)

  secret_id = aws_secretsmanager_secret.redis_credentials[0].id
  secret_string = jsonencode({
    password = random_password.redis_password.result
    host     = "redis-host-placeholder"  # Will be updated when ElastiCache is enabled
    port     = 6379
    engine   = "redis"
  })
}

# Grafana Admin Secret
resource "aws_secretsmanager_secret" "grafana_credentials" {
  count = 1  # Set to 0 to disable

  name                    = "${var.environment}-grafana-credentials"
  description             = "Grafana admin credentials for ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.environment}-grafana-credentials"
    Environment = var.environment
    Service     = "Grafana"
  }
}

resource "aws_secretsmanager_secret_version" "grafana_credentials" {
  count = length(aws_secretsmanager_secret.grafana_credentials)

  secret_id = aws_secretsmanager_secret.grafana_credentials[0].id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.grafana_password.result
    url      = "http://${aws_instance.monitoring[0].public_ip}:3000"
  })
}

# ArgoCD Admin Secret
resource "aws_secretsmanager_secret" "argocd_credentials" {
  count = 1  # Set to 0 to disable

  name                    = "${var.environment}-argocd-credentials"
  description             = "ArgoCD admin credentials for ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.environment}-argocd-credentials"
    Environment = var.environment
    Service     = "ArgoCD"
  }
}

resource "aws_secretsmanager_secret_version" "argocd_credentials" {
  count = length(aws_secretsmanager_secret.argocd_credentials)

  secret_id = aws_secretsmanager_secret.argocd_credentials[0].id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.argocd_password.result
    url      = "http://${aws_instance.kubernetes[0].public_ip}:30080"
  })
}

# Application Secrets (for your apps)
resource "aws_secretsmanager_secret" "app_secrets" {
  count = 1  # Set to 0 to disable

  name                    = "${var.environment}-app-secrets"
  description             = "Application secrets for ${var.environment}"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.environment}-app-secrets"
    Environment = var.environment
    Service     = "Application"
  }
}

resource "aws_secretsmanager_secret_version" "app_secrets" {
  count = length(aws_secretsmanager_secret.app_secrets)

  secret_id = aws_secretsmanager_secret.app_secrets[0].id
  secret_string = jsonencode({
    jwt_secret     = random_password.mysql_password.result  # Reuse for simplicity
    api_key        = random_password.redis_password.result  # Reuse for simplicity
    encryption_key = random_password.grafana_password.result  # Reuse for simplicity
    webhook_secret = random_password.argocd_password.result  # Reuse for simplicity
  })
}

# IAM Policy for Secrets Manager Access
resource "aws_iam_policy" "secrets_manager_access" {
  name = "${var.environment}-secrets-manager-access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = [
          aws_secretsmanager_secret.mysql_credentials[0].arn,
          aws_secretsmanager_secret.redis_credentials[0].arn,
          aws_secretsmanager_secret.grafana_credentials[0].arn,
          aws_secretsmanager_secret.argocd_credentials[0].arn,
          aws_secretsmanager_secret.app_secrets[0].arn
        ]
      }
    ]
  })

  tags = {
    Name        = "${var.environment}-secrets-manager-access"
    Environment = var.environment
  }
}

# Attach Secrets Manager policy to ECS Task Role
resource "aws_iam_role_policy_attachment" "ecs_task_secrets_access" {
  count = length(aws_secretsmanager_secret.app_secrets)

  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.secrets_manager_access.arn
}

# Attach Secrets Manager policy to Glue Service Role
resource "aws_iam_role_policy_attachment" "glue_secrets_access" {
  count = length(aws_secretsmanager_secret.app_secrets)

  role       = aws_iam_role.glue_service_role.name
  policy_arn = aws_iam_policy.secrets_manager_access.arn
}
