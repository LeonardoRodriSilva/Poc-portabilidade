resource "aws_dynamodb_table" "portabilidade" {
  name         = "${var.project_name}-portabilidade-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id_beneficios"

  attribute {
    name = "id_beneficios"
    type = "S"
  }

  # GSI para consultar por banco de origem
  attribute {
    name = "banco_origem"
    type = "S"
  }

  attribute {
    name = "data_processamento"
    type = "S"
  }

  global_secondary_index {
    name            = "BancoOrigemIndex"
    hash_key        = "banco_origem"
    range_key       = "data_processamento"
    projection_type = "ALL"
  }

  # Backup automático
  point_in_time_recovery {
    enabled = true
  }

  # TTL para limpeza automática (opcional)
  ttl {
    attribute_name = "ttl"
    enabled        = true
  }

  tags = {
    Name = "${var.project_name}-dynamodb"
  }
}