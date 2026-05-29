variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  type        = string
  default     = "adfs"
}

variable "lambda_function_name" {
  description = "Lambda function name"
  type        = string
}

variable "capacity_provider_name" {
  description = "Lambda capacity provider name"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets for Lambda Managed Instances"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups for Lambda Managed Instances"
  type        = list(string)
}

variable "instance_types" {
  description = "Allowed EC2 instance types"
  type        = list(string)
}

variable "architectures" {
  description = "CPU architectures"
  type        = list(string)
}

variable "lambda_memory_size" {
  description = "Lambda memory size in MB"
  type        = number
  default     = 4096
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.14"
}

variable "lambda_handler" {
  description = "Lambda handler"
  type        = string
  default     = "lambda.handler"
}

variable "lambda_publish" {
  description = "Publish Lambda version"
  type        = bool
  default     = true
}

variable "execution_environment_memory_gib_per_vcpu" {
  description = "Execution environment memory per vCPU"
  type        = number
  default     = 4.0
}

variable "per_execution_environment_max_concurrency" {
  description = "Per environment max concurrency"
  type        = number
  default     = 10
}

variable "capacity_provider_scaling_config" {
  description = "Lambda capacity provider scaling configuration"
  type = object({
    scaling_mode = string
  })
  default = {
    scaling_mode = "Auto"
  }
}

# Scheduled Scaling Variables
variable "enable_scheduled_scaling" {
  description = "Enable scheduled scaling for Lambda managed instances"
  type        = bool
  default     = false
}

variable "scheduler_timezone" {
  description = "Timezone for EventBridge Scheduler (e.g., 'UTC', 'US/Eastern', 'Europe/London')"
  type        = string
  default     = "UTC"
}

variable "scaling_schedules" {
  description = <<-EOT
    List of scaling schedules to apply to the Lambda function.
    Each schedule should have a name, description, cron/rate expression, and scaling config.
    
    Example:
    [
      {
        name                        = "scale-up-morning"
        description                 = "Scale up at 8 AM UTC"
        schedule_expression         = "cron(0 8 * * ? *)"
        qualifier                   = "$LATEST.PUBLISHED"
        min_execution_environments  = 100
        max_execution_environments  = 1000
      },
      {
        name                        = "scale-down-evening"
        description                 = "Scale down at 6 PM UTC"
        schedule_expression         = "cron(0 18 * * ? *)"
        qualifier                   = "$LATEST.PUBLISHED"
        min_execution_environments  = 5
        max_execution_environments  = 20
      }
    ]
  EOT
  type = list(object({
    name                        = string
    description                 = string
    schedule_expression         = string
    qualifier                   = string
    min_execution_environments  = number
    max_execution_environments  = number
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

