# Cria um ZIP com seu código Python atual
data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/lambda_function.zip"

  source {
    content  = file("${path.module}/lambda-python/lambda_function.py") 
    filename = "lambda_function.py"
  }
}

resource "aws_lambda_function" "validar_arquivo" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "POC_ValidarArquivo"
  role            = aws_iam_role.lambda_role.arn
  handler         = var.lambda_handler  
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  runtime         = var.lambda_runtime  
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

  tags = {
    Name = "${var.project_name}-lambda-validar"
  }
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.validar_arquivo.function_name}"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-lambda-logs"
  }
}