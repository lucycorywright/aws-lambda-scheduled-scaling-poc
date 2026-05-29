output "lambda_function_name" {
  value = module.lambda_managed_instances.lambda_function_name
}

output "lambda_function_arn" {
  value = module.lambda_managed_instances.lambda_function_arn
}

output "capacity_provider_arn" {
  value = module.lambda_managed_instances.capacity_provider_arn
}

# Scheduled Scaling Outputs
output "scheduler_role_arn" {
  description = "ARN of the EventBridge Scheduler IAM role"
  value       = try(module.scheduled_scaling[0].scheduler_role_arn, null)
}

output "scheduler_role_name" {
  description = "Name of the EventBridge Scheduler IAM role"
  value       = try(module.scheduled_scaling[0].scheduler_role_name, null)
}

output "scaling_schedule_arns" {
  description = "Map of scaling schedule names to their ARNs"
  value       = try(module.scheduled_scaling[0].schedule_arns, {})
}

output "scaling_schedule_names" {
  description = "List of created EventBridge Scheduler schedule names"
  value       = try(module.scheduled_scaling[0].schedule_names, [])
}

