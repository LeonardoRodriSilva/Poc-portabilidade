# Configurações HLG - São Paulo
aws_region          = "sa-east-1"
environment         = "hlg"
project_name        = "poc-inss"
lambda_runtime      = "java21"
lambda_handler      = "com.portabilidade.ProcessLineHandler::handleRequest"
lambda_memory       = 1024
lambda_timeout      = 90
dynamodb_table_name = "poc-inss-portabilidade-hlg"
bucket_name         = "poc-inss-entrada-hlg-sa"  # ← Nome único para sa-east-1
upload_prefix       = "upload/"
max_concurrency     = 1000