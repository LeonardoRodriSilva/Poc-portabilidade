resource "aws_dynamodb_table" "portabilidade" {
  name = "${var.project_name}-portabilidade-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id_beneficios"

  attribute {
    name = "id_beneficios"
    type = "S"
  }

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

  point_in_time_recovery {
    enabled = var.environment == "prd"  
  }

  ttl {
    attribute_name = "ttl"
    enabled        = true
  }

  tags = {
    Name        = "${var.project_name}-dynamodb-${var.environment}"
    Environment = var.environment
  }
}