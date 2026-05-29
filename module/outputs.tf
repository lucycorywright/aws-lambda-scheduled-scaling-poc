output "scheduler_role_arn" {
  description = "ARN of the EventBridge Scheduler IAM role"
  value       = aws_iam_role.eventbridge_scheduler_role.arn
}

output "scheduler_role_name" {
  description = "Name of the EventBridge Scheduler IAM role"
  value       = aws_iam_role.eventbridge_scheduler_role.name
}

output "schedule_arns" {
  description = "Map of schedule names to their ARNs"
  value = {
    for name, schedule in aws_scheduler_schedule.scaling_schedule :
    name => schedule.arn
  }
}

output "schedule_names" {
  description = "List of created EventBridge Scheduler schedule names"
  value = [
    for name in keys(aws_scheduler_schedule.scaling_schedule) :
    name
  ]
}
