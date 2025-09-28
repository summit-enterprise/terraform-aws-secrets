output "secrets_manager_arns" {
  description = "ARNs of the secrets in AWS Secrets Manager"
  value = {
    mysql_credentials   = aws_secretsmanager_secret.mysql_credentials[0].arn
    redis_credentials   = aws_secretsmanager_secret.redis_credentials[0].arn
    grafana_credentials = aws_secretsmanager_secret.grafana_credentials[0].arn
    argocd_credentials  = aws_secretsmanager_secret.argocd_credentials[0].arn
    app_secrets         = aws_secretsmanager_secret.app_secrets[0].arn
  }
}

output "secrets_manager_names" {
  description = "Names of the secrets in AWS Secrets Manager"
  value = {
    mysql_credentials   = aws_secretsmanager_secret.mysql_credentials[0].name
    redis_credentials   = aws_secretsmanager_secret.redis_credentials[0].name
    grafana_credentials = aws_secretsmanager_secret.grafana_credentials[0].name
    argocd_credentials  = aws_secretsmanager_secret.argocd_credentials[0].name
    app_secrets         = aws_secretsmanager_secret.app_secrets[0].name
  }
}

output "secrets_retrieval_commands" {
  description = "AWS CLI commands to retrieve secrets"
  value = {
    mysql   = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.mysql_credentials[0].name} --query SecretString --output text | jq ."
    redis   = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.redis_credentials[0].name} --query SecretString --output text | jq ."
    grafana = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.grafana_credentials[0].name} --query SecretString --output text | jq ."
    argocd  = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.argocd_credentials[0].name} --query SecretString --output text | jq ."
    app     = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.app_secrets[0].name} --query SecretString --output text | jq ."
  }
}
