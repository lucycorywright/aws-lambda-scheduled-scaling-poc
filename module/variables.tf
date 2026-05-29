variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "lambda_function_name" {
  description = "Name of the Lambda function to apply scheduled scaling to"
  type        = string
}

variable "scaling_schedules" {
  description = "List of scaling schedules to apply to the Lambda function"
  type = list(object({
    name                          = string
    description                   = string
    schedule_expression           = string
    qualifier                     = string
    min_execution_environments    = number
    max_execution_environments    = number
  }))

  validation {
    condition = alltrue([
      for schedule in var.scaling_schedules :
      can(regex("^(cron|rate)\\(", schedule.schedule_expression))
    ])
    error_message = "Each schedule_expression must be a valid EventBridge cron or rate expression (e.g., 'cron(0 8 * * ? *)' or 'rate(30 minutes)')."
  }

  validation {
    condition = alltrue([
      for schedule in var.scaling_schedules :
      schedule.min_execution_environments <= schedule.max_execution_environments
    ])
    error_message = "min_execution_environments must be less than or equal to max_execution_environments for each schedule."
  }

  validation {
    condition = alltrue([
      for schedule in var.scaling_schedules :
      schedule.min_execution_environments >= 0 && schedule.max_execution_environments >= 0
    ])
    error_message = "Execution environment values must be non-negative integers."
  }
}

variable "scheduler_timezone" {
  description = "Timezone for the EventBridge Scheduler schedules"
  type        = string
  default     = "UTC"

  validation {
    condition = contains(
      ["UTC", "US/Eastern", "US/Central", "US/Mountain", "US/Pacific", "Europe/London", "Europe/Paris", "Asia/Tokyo", "Asia/Singapore", "Australia/Sydney"],
      var.scheduler_timezone
    ) || can(regex("^[A-Za-z_]+/[A-Za-z_]+$", var.scheduler_timezone))
    error_message = "scheduler_timezone must be a valid IANA timezone (e.g., 'UTC', 'US/Eastern', 'Europe/London')."
  }
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
