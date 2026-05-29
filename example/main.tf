provider "aws" {
  region  = var.aws_region
  profile = "adfs"
}

module "lambda_managed_instances" {
  source = "git::https://github.com/lucycorywright/aws-lambda-manged-instances-poc.git//module"

    lambda_function_name   = var.lambda_function_name
  capacity_provider_name = var.capacity_provider_name
  subnet_ids             = var.subnet_ids
  security_group_ids     = var.security_group_ids
  instance_types         = var.instance_types
  architectures          = var.architectures
  lambda_source_file     = "${path.root}/lambda.py"

  lambda_memory_size                         = var.lambda_memory_size
  lambda_runtime                             = var.lambda_runtime
  lambda_handler                             = var.lambda_handler
  lambda_publish                             = var.lambda_publish

  execution_environment_memory_gib_per_vcpu  = var.execution_environment_memory_gib_per_vcpu
  per_execution_environment_max_concurrency  = var.per_execution_environment_max_concurrency

  capacity_provider_scaling_config = var.capacity_provider_scaling_config
}

# Optional: Add scheduled scaling for the Lambda function
module "scheduled_scaling" {
  count = var.enable_scheduled_scaling ? 1 : 0

  source = "../module"

  aws_region            = var.aws_region
  lambda_function_name  = module.lambda_managed_instances.lambda_function_name
  scaling_schedules     = var.scaling_schedules
  scheduler_timezone    = var.scheduler_timezone
  tags                  = var.tags

  depends_on = [module.lambda_managed_instances]
}