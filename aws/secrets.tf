# VULN: hardcoded secrets in Terraform resource definitions

# VULN: KMS key without rotation (CKV_AWS_7)
resource "aws_kms_key" "no_rotation" {
  description             = "KMS key without rotation"
  deletion_window_in_days = 7

  # VULN: rotation disabled
  enable_key_rotation = false
}

# VULN: Secrets Manager secret with plaintext value in Terraform
resource "aws_secretsmanager_secret" "db_secret" {
  name = "terragoat/db-password"
  # VULN: no KMS key
  # kms_key_id = ...
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id = aws_secretsmanager_secret.db_secret.id
  # VULN: secret value hardcoded in TF state
  secret_string = jsonencode({
    username = "admin"
    password = "HardcodedPassword123!"
  })
}

# VULN: SSM parameter with SecureString not used — plaintext secret
resource "aws_ssm_parameter" "api_key" {
  name  = "/terragoat/api-key"
  type  = "String"
  value = "sk-prod-HARDCODED-API-KEY-12345"
  # VULN: should be SecureString with KMS
}

# VULN: Lambda with env var secrets (CKV_AWS_45)
resource "aws_lambda_function" "insecure" {
  filename      = "lambda.zip"
  function_name = "terragoat-insecure"
  role          = aws_iam_role.overly_permissive.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"

  environment {
    variables = {
      # VULN: plaintext secret in Lambda env var
      DB_PASSWORD = "PlaintextDBPass123!"
      API_SECRET  = "plaintext-api-secret-key"
    }
  }

  # VULN: no KMS encryption for env vars (CKV_AWS_45)
  # kms_key_arn = ...

  # VULN: no VPC config (CKV_AWS_117)
  # VULN: no reserved concurrency (CKV_AWS_115)
  # VULN: no dead letter config (CKV_AWS_116)
  # VULN: X-Ray tracing disabled (CKV_AWS_50)
  tracing_config {
    mode = "PassThrough"
  }
}
