resource "aws_sfn_state_machine" "portabilidade" {
  name     = "${var.project_name}-portabilidade-${var.environment}"  
  role_arn = aws_iam_role.step_functions_role.arn
  type     = "STANDARD"

  definition = jsonencode({
    Comment = "POC Portabilidade - Leitura Paralela com Distributed Map"
    StartAt = "Processamento Paralelo (Map)"
    States = {
      "Processamento Paralelo (Map)" = {
        Type  = "Map"
        Label = "ProcessamentoPortabilidade"

        ItemReader = {
          Resource = "arn:aws:states:::s3:getObject"
          ReaderConfig = {
            InputType          = "CSV"
            CSVHeaderLocation  = "GIVEN"
            CSVHeaders         = ["linha"]
          }
          Parameters = {
            "Bucket.$" = "$.detail.bucket.name"
            "Key.$"    = "$.detail.object.key"
          }
        }

        ItemProcessor = {
          ProcessorConfig = {
            Mode          = "DISTRIBUTED"
            ExecutionType = "EXPRESS"
          }
          StartAt = "ProcessarLinha"  # ← Nome melhor
          States = {
            "ProcessarLinha" = {
              Type     = "Task"
              Resource = aws_lambda_function.validar_arquivo.arn
              Retry = [
                {
                  ErrorEquals     = ["States.TaskFailed", "Lambda.ServiceException"]
                  IntervalSeconds = 2
                  MaxAttempts     = 3
                  BackoffRate     = 2.0
                }
              ]
              Catch = [
                {
                  ErrorEquals = ["States.ALL"]
                  ResultPath  = "$.error"
                  Next        = "RegistrarErro"
                }
              ]
              End = true
            }
            "RegistrarErro" = {
              Type   = "Pass"
              Result = "Erro registrado no CloudWatch"
              End    = true
            }
          }
        }

        MaxConcurrency = var.max_concurrency

        End = true
      }
    }
  })

  logging_configuration {
    log_destination        = "${aws_cloudwatch_log_group.step_functions_logs.arn}:*"
    include_execution_data = true
    level                  = "ALL"
  }

  tracing_configuration {
    enabled = true
  }

  tags = {
    Name        = "${var.project_name}-step-functions-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_log_group" "step_functions_logs" {
  name              = "/aws/vendedlogs/states/${var.project_name}-${var.environment}"
  retention_in_days = var.environment == "prd" ? 30 : 7

  tags = {
    Name        = "${var.project_name}-sfn-logs-${var.environment}"
    Environment = var.environment
  }
}