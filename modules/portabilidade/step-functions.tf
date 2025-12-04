resource "aws_sfn_state_machine" "portabilidade" {
  name     = "POC_Portabilidade"
  role_arn = aws_iam_role.step_functions_role.arn
  type     = "STANDARD"  # Precisa ser STANDARD para Distributed Map

  definition = jsonencode({
    Comment = "POC Portabilidade - Leitura Paralela com Distributed Map"
    StartAt = "Processamento Paralelo (Map)"
    States = {
      "Processamento Paralelo (Map)" = {
        Type  = "Map"
        Label = "ProcessamentoPortabilidade"

        # ItemReader - Lê CSV direto do S3!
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

        # ItemProcessor - Processa cada linha
        ItemProcessor = {
          ProcessorConfig = {
            Mode          = "DISTRIBUTED"  # Distributed Map!
            ExecutionType = "EXPRESS"      # Express para performance
          }
          StartAt = "Lambda Java"
          States = {
            "Lambda Java" = {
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
                  Next        = "Registrar Erro"
                }
              ]
              End = true
            }
            "Registrar Erro" = {
              Type   = "Pass"
              Result = "Erro registrado no CloudWatch"
              End    = true
            }
          }
        }

        MaxConcurrency = var.max_concurrency  # 1000!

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
    enabled = true  # X-Ray tracing
  }

  tags = {
    Name = "${var.project_name}-step-functions"
  }
}

# CloudWatch Log Group para Step Functions
resource "aws_cloudwatch_log_group" "step_functions_logs" {
  name              = "/aws/vendedlogs/states/${var.project_name}-${var.environment}"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-sfn-logs"
  }
}