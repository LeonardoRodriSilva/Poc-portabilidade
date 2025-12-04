terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend do Terraform Cloud
  cloud {
    organization = "poc_portabilidade"
    
    workspaces {
      name = "dev"
    }
  }
}

# Declara as variáveis que vêm do terraform.tfvars
variable "aws_region" {
  type = string
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}

variable "lambda_runtime" {
  type = string
}

variable "lambda_handler" {
  type = string
}

variable "lambda_memory" {
  type = number
}

variable "lambda_timeout" {
  type = number
}

variable "dynamodb_table_name" {
  type = string
}

variable "bucket_name" {
  type = string
}

variable "upload_prefix" {
  type = string
}

variable "max_concurrency" {
  type = number
}

# Provider AWS
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Módulo
module "portabilidade" {
  source = "../../modules/portabilidade"

  aws_region          = var.aws_region
  environment         = var.environment
  project_name        = var.project_name
  lambda_runtime      = var.lambda_runtime
  lambda_handler      = var.lambda_handler
  lambda_memory       = var.lambda_memory
  lambda_timeout      = var.lambda_timeout
  dynamodb_table_name = var.dynamodb_table_name
  bucket_name         = var.bucket_name
  upload_prefix       = var.upload_prefix
  max_concurrency     = var.max_concurrency
}

# Outputs
output "summary" {
  description = "Resumo da infraestrutura DEV"
  value       = module.portabilidade.summary
}

output "s3_bucket_name" {
  value = module.portabilidade.s3_bucket_name
}

output "dynamodb_table_name" {
  value = module.portabilidade.dynamodb_table_name
}

output "lambda_function_name" {
  value = module.portabilidade.lambda_function_name
}

output "step_functions_name" {
  value = module.portabilidade.step_functions_name
}