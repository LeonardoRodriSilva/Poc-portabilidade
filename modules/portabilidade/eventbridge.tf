resource "aws_cloudwatch_event_rule" "gatilho_arquivo_portabilidade" {
  name        = "${var.project_name}-gatilho-${var.environment}" 
  description = "Trigger Step Functions quando arquivo é criado em ${var.upload_prefix}"

  event_pattern = jsonencode({
    source      = ["aws.s3"]
    detail-type = ["Object Created"]
    detail = {
      bucket = {
        name = [aws_s3_bucket.entrada.bucket]
      }
      object = {
        key = [{
          prefix = var.upload_prefix
        }]
      }
    }
  })

  tags = {
    Name        = "${var.project_name}-eventbridge-rule-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_event_target" "step_functions_target" {
  rule      = aws_cloudwatch_event_rule.gatilho_arquivo_portabilidade.name
  target_id = "InvokeStepFunctions"
  arn       = aws_sfn_state_machine.portabilidade.arn
  role_arn  = aws_iam_role.eventbridge_role.arn

  input_transformer {
    input_paths = {
      bucket = "$.detail.bucket.name"
      key    = "$.detail.object.key"
      time   = "$.time"
    }
    input_template = <<-EOT
      {
        "detail": {
          "bucket": {
            "name": <bucket>
          },
          "object": {
            "key": <key>
          }
        },
        "time": <time>
      }
    EOT
  }
}