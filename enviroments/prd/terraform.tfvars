# Configurações PRD - Mais recursos!
aws_region          = "us-east-1"
environment         = "prd"
project_name        = "poc-inss"
lambda_runtime      = "python3.11"
lambda_handler      = "lambda_function.lambda_handler"
lambda_memory       = 1024  # ← Dobro
lambda_timeout      = 120   # ← Mais tempo
dynamodb_table_name = "poc-inss-portabilidade-prd"
bucket_name         = "poc-inss-entrada"
upload_prefix       = "upload/"
max_concurrency     = 5000  # ← 5x mais!