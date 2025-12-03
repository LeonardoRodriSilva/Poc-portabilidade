variable "aws_region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Ambiente"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Nome do projeto"
  type        = string
  default     = "poc-inss"
}

variable "bucket_name" {
  description = "Nome do bucket S3"
  type        = string
  default     = "poc-inss-entrada"
}

variable "upload_prefix" {
  description = "Prefixo para upload de arquivos"
  type        = string
  default     = "upload/"
}

variable "lambda_runtime" {
  description = "Runtime da Lambda"
  type        = string
  default     = "python3.12"
}

variable "lambda_handler" {
  description = "Handler da Lambda"
  type        = string
  default     = "lambda_function.lambda_handler"
}

variable "lambda_memory" {
  description = "Memória da Lambda em MB"
  type        = number
  default     = 512
}

variable "lambda_timeout" {
  description = "Timeout da Lambda em segundos"
  type        = number
  default     = 60
}

variable "max_concurrency" {
  description = "Concorrência máxima do Distributed Map"
  type        = number
  default     = 1000
}

variable "dynamodb_table_name" {
  description = "Nome da tabela DynamoDB"
  type        = string
  default     = "poc-inss-portabilidade-dev"
}