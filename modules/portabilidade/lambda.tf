# Decide qual código usar baseado no runtime
locals {
  is_python = var.lambda_runtime == "python3.11"
  is_java   = contains(["java17", "java21"], var.lambda_runtime)  # ← Suporta Java 17 e 21
}

# Empacota código Python
data "archive_file" "lambda_python_zip" {
  count = local.is_python ? 1 : 0
  
  type        = "zip"
  output_path = "${path.module}/lambda_function_python.zip"

  source {
    content  = file("${path.module}/../lambda-python/lambda_function.py")
    filename = "lambda_function.py"
  }
}

data "archive_file" "lambda_java_zip" {
  count = local.is_java ? 1 : 0
  
  type        = "zip"
  output_path = "${path.module}/lambda_function_java.zip"

  source {
    content  = filebase64("${path.module}/../lambda-java/untitled/build/libs/lambda-validar-arquivo.jar")  # ← ADICIONA "untitled"!
    filename = "lambda-validar-arquivo.jar"
  }
}

resource "aws_lambda_function" "validar_arquivo" {
  filename         = local.is_python ? data.archive_file.lambda_python_zip[0].output_path : data.archive_file.lambda_java_zip[0].output_path
  function_name    = "${var.project_name}-validar-arquivo-${var.environment}"
  role            = aws_iam_role.lambda_role.arn
  handler         = var.lambda_handler
  source_code_hash = local.is_python ? data.archive_file.lambda_python_zip[0].output_base64sha256 : data.archive_file.lambda_java_zip[0].output_base64sha256
  runtime         = var.lambda_runtime  # ← java21
  memory_size     = var.lambda_memory
  timeout         = var.lambda_timeout

  environment {
    variables = {
      DYNAMODB_TABLE = var.dynamodb_table_name
      ENVIRONMENT    = var.environment
    }
  }

  tracing_config {
    mode = "Active"
  }

  # SnapStart para Java (reduz cold start)
  dynamic "snap_start" {
    for_each = local.is_java ? [1] : []
    content {
      apply_on = "PublishedVersions"
    }
  }

  tags = {
    Name        = "${var.project_name}-lambda-${var.environment}"
    Environment = var.environment
    Runtime     = var.lambda_runtime
  }
}

resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.validar_arquivo.function_name}"
  retention_in_days = var.environment == "prd" ? 30 : 7

  tags = {
    Name        = "${var.project_name}-lambda-logs-${var.environment}"
    Environment = var.environment
  }
}