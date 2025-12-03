output "s3_bucket_name" {
  description = "Nome do bucket S3"
  value       = aws_s3_bucket.entrada.bucket
}

output "s3_bucket_arn" {
  description = "ARN do bucket S3"
  value       = aws_s3_bucket.entrada.arn
}

output "dynamodb_table_name" {
  description = "Nome da tabela DynamoDB"
  value       = aws_dynamodb_table.portabilidade.name
}

output "lambda_function_name" {
  description = "Nome da função Lambda"
  value       = aws_lambda_function.validar_arquivo.function_name
}

output "lambda_function_arn" {
  description = "ARN da função Lambda"
  value       = aws_lambda_function.validar_arquivo.arn
}

output "step_functions_arn" {
  description = "ARN da State Machine"
  value       = aws_sfn_state_machine.portabilidade.arn
}

output "step_functions_name" {
  description = "Nome da State Machine"
  value       = aws_sfn_state_machine.portabilidade.name
}

output "eventbridge_rule_name" {
  description = "Nome da regra EventBridge"
  value       = aws_cloudwatch_event_rule.gatilho_arquivo_portabilidade.name
}

output "summary" {
  description = "Resumo completo da infraestrutura"
  value = {
    region              = var.aws_region
    environment         = var.environment
    s3_bucket           = aws_s3_bucket.entrada.bucket
    upload_prefix       = var.upload_prefix
    dynamodb_table      = aws_dynamodb_table.portabilidade.name
    lambda_function     = aws_lambda_function.validar_arquivo.function_name
    step_functions_name = aws_sfn_state_machine.portabilidade.name
    eventbridge_rule    = aws_cloudwatch_event_rule.gatilho_arquivo_portabilidade.name
    max_concurrency     = var.max_concurrency
  }
}