locals {
  name_prefix   = "${var.project_name}-${var.environment}"
  function_name = "${local.name_prefix}-order-processor"
}

data "archive_file" "order_processor" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/order_processor.zip"
}

# tfsec:ignore:aws-cloudwatch-log-group-customer-key
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = 7
}

# tfsec:ignore:aws-lambda-enable-tracing
resource "aws_lambda_function" "order_processor" {
  function_name    = local.function_name
  role             = var.lambda_role_arn
  runtime          = "python3.12"
  handler          = "handler.lambda_handler"
  filename         = data.archive_file.order_processor.output_path
  source_code_hash = data.archive_file.order_processor.output_base64sha256
  memory_size      = 128
  timeout          = 15

  vpc_config {
    subnet_ids         = var.private_app_subnet_ids
    security_group_ids = [var.lambda_security_group_id]
  }

  environment {
    variables = {
      SSM_DB_PREFIX = var.ssm_db_prefix
    }
  }

  depends_on = [aws_cloudwatch_log_group.lambda]

  tags = {
    Name = local.function_name
  }
}

resource "aws_lambda_event_source_mapping" "sqs" {
  event_source_arn        = var.sqs_queue_arn
  function_name           = aws_lambda_function.order_processor.arn
  batch_size              = 5
  function_response_types = ["ReportBatchItemFailures"]
}
