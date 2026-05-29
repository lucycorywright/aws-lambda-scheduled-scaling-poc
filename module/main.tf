# EventBridge Scheduler IAM Role for Lambda Scaling
resource "aws_iam_role" "eventbridge_scheduler_role" {
  name               = "${var.lambda_function_name}-scheduler-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.lambda_function_name}-scheduler-role"
    }
  )
}

# IAM Policy for EventBridge Scheduler to call PutFunctionScalingConfig
resource "aws_iam_role_policy" "eventbridge_scheduler_policy" {
  name = "${var.lambda_function_name}-scheduler-policy"
  role = aws_iam_role.eventbridge_scheduler_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "lambda:PutFunctionScalingConfig"
        ]
        Resource = "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${var.lambda_function_name}:*"
      }
    ]
  })
}

# Data source to get current AWS account ID
data "aws_caller_identity" "current" {}

# EventBridge Scheduler Schedules for each scaling configuration
resource "aws_scheduler_schedule" "scaling_schedule" {
  for_each = {
    for idx, schedule in var.scaling_schedules : 
    schedule.name => schedule
  }

  name                = "${var.lambda_function_name}-${each.value.name}"
  description         = "Scheduled scaling for ${var.lambda_function_name}: ${each.value.description}"
  schedule_expression = each.value.schedule_expression
  timezone            = var.scheduler_timezone
  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:lambda:PutFunctionScalingConfig"
    role_arn = aws_iam_role.eventbridge_scheduler_role.arn

    input = jsonencode({
      FunctionName = var.lambda_function_name
      Qualifier    = each.value.qualifier
      FunctionScalingConfig = {
        MinExecutionEnvironments = each.value.min_execution_environments
        MaxExecutionEnvironments = each.value.max_execution_environments
      }
    })
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.lambda_function_name}-${each.value.name}"
    }
  )
}
