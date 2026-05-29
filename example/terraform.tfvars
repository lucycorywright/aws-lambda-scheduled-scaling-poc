aws_region = "us-east-1"
aws_profile = "adfs"

lambda_function_name   = "poc_lambda_function"
capacity_provider_name = "poc_capacity_provider"

instance_types = ["c6i.2xlarge", "c7i.2xlarge"]
architectures  = ["x86_64"]

subnet_ids = [
  "subnet-02168b63224a04c56"
]

security_group_ids = [
  "sg-0f2d9afbe4bff3866"
]

execution_environment_memory_gib_per_vcpu = 4.0
per_execution_environment_max_concurrency = 10

capacity_provider_scaling_config = {
  scaling_mode = "Auto"
}

# Scheduled Scaling Configuration
enable_scheduled_scaling = true
scheduler_timezone       = "UTC"

scaling_schedules = [
  {
    name                        = "scale-up-morning"
    description                 = "Scale up at 8 AM UTC for peak hours"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 1000
  },
  {
    name                        = "scale-down-evening"
    description                 = "Scale down at 6 PM UTC after peak hours"
    schedule_expression         = "cron(0 18 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 20
  },
  {
    name                        = "deactivate-night"
    description                 = "Deactivate at 10 PM UTC during off-peak hours"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  },
  {
    name                        = "reactivate-morning"
    description                 = "Reactivate at 7 AM UTC before peak hours"
    schedule_expression         = "cron(0 7 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 20
  }
]

tags = {
  Project     = "Lambda-Managed-Instances"
  Environment = "POC"
  ManagedBy   = "Terraform"
}

