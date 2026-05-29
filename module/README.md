# Scheduled Scaling Module for Lambda Managed Instances

This Terraform module enables scheduled scaling for AWS Lambda managed instances using Amazon EventBridge Scheduler. It allows you to automatically adjust your function's minimum and maximum execution environments on a recurring schedule to match your traffic patterns.

## Features

- **Automatic Scaling Schedules**: Define multiple cron or rate-based schedules to scale your Lambda function up/down
- **IAM Integration**: Automatically creates and configures an IAM role with permissions to call `PutFunctionScalingConfig`
- **Timezone Support**: Define schedules in your preferred timezone
- **Multiple Scaling Scenarios**: Support for peak-hour scaling, off-peak deactivation, and reactivation
- **Validation**: Built-in validation for cron expressions and scaling parameters

## Prerequisites

- AWS Account with appropriate permissions
- Lambda function with managed instances enabled
- Terraform >= 1.0

## Usage

### Basic Configuration

```hcl
module "scheduled_scaling" {
  source = "./modules/scheduled_scaling"

  aws_region           = "us-east-1"
  lambda_function_name = "my-lambda-function"
  
  scaling_schedules = [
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
  
  scheduler_timezone = "UTC"
}
```

## Module Variables

### Required Variables

- **`aws_region`** (string): AWS region where resources will be created
- **`lambda_function_name`** (string): Name of the Lambda function to apply scheduled scaling
- **`scaling_schedules`** (list of objects): List of scaling schedules with the following properties:
  - `name` (string): Unique name for the schedule
  - `description` (string): Description of what the schedule does
  - `schedule_expression` (string): Cron or rate expression (e.g., `"cron(0 8 * * ? *)"`)
  - `qualifier` (string): Lambda function qualifier (e.g., `"$LATEST.PUBLISHED"`)
  - `min_execution_environments` (number): Minimum execution environments
  - `max_execution_environments` (number): Maximum execution environments

### Optional Variables

- **`scheduler_timezone`** (string, default: `"UTC"`): Timezone for schedules
  - Supported values: `UTC`, `US/Eastern`, `US/Central`, `US/Mountain`, `US/Pacific`, `Europe/London`, `Europe/Paris`, `Asia/Tokyo`, `Asia/Singapore`, `Australia/Sydney`, or any valid IANA timezone
- **`tags`** (map of strings, default: `{}`): Tags to apply to all resources

## Module Outputs

- **`scheduler_role_arn`**: ARN of the EventBridge Scheduler IAM role
- **`scheduler_role_name`**: Name of the EventBridge Scheduler IAM role
- **`schedule_arns`**: Map of schedule names to their ARNs
- **`schedule_names`**: List of created schedule names

## Cron Expression Examples

| Use Case | Expression | Time (UTC) |
|----------|-----------|-----------|
| 8:00 AM daily | `cron(0 8 * * ? *)` | 08:00 |
| 6:00 PM daily | `cron(0 18 * * ? *)` | 18:00 |
| 10:00 PM daily | `cron(0 22 * * ? *)` | 22:00 |
| 7:00 AM on weekdays | `cron(0 7 ? * MON-FRI *)` | 07:00 Mon-Fri |
| Every 30 minutes | `rate(30 minutes)` | Every 30 min |
| Every 1 hour | `rate(1 hour)` | Every hour |

## Common Scaling Scenarios

### Scenario 1: Peak Hour Scaling

Scale up at 8 AM and scale down at 6 PM UTC:

```hcl
scaling_schedules = [
  {
    name                        = "scale-up-morning"
    description                 = "Scale up before peak hours"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 1000
  },
  {
    name                        = "scale-down-evening"
    description                 = "Scale down after peak hours"
    schedule_expression         = "cron(0 18 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 20
  }
]
```

### Scenario 2: Deactivate During Off-Peak Hours

Deactivate at 10 PM and reactivate at 7 AM:

```hcl
scaling_schedules = [
  {
    name                        = "deactivate-night"
    description                 = "Deactivate during off-peak hours"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  },
  {
    name                        = "reactivate-morning"
    description                 = "Reactivate in the morning"
    schedule_expression         = "cron(0 7 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 20
  }
]
```

### Scenario 3: Weekday vs Weekend Scaling

Different configurations for business days vs weekends:

```hcl
scaling_schedules = [
  {
    name                        = "scale-up-weekday-morning"
    description                 = "Scale up on weekday mornings"
    schedule_expression         = "cron(0 8 ? * MON-FRI *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 1000
  },
  {
    name                        = "scale-down-weekday-evening"
    description                 = "Scale down on weekday evenings"
    schedule_expression         = "cron(0 18 ? * MON-FRI *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 100
  },
  {
    name                        = "scale-down-weekends"
    description                 = "Lower scaling on weekends"
    schedule_expression         = "cron(0 0 ? * SAT,SUN *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 50
  }
]
```

## Important Considerations

1. **Qualifier Parameter**: Use `"$LATEST.PUBLISHED"` to target the published version of your function, or `"$LATEST"` for the latest version.

2. **Execution Deactivation**: Setting both `min_execution_environments` and `max_execution_environments` to 0 will deactivate the function without deleting it. Reactivation requires an explicit schedule with non-zero values.

3. **Scaling Latency**: Function scaling takes time to provision or deprovision execution environments. If traffic more than doubles within 5 minutes of a scale-up, you may still experience throttles.

4. **Timezone Support**: Cron expressions in EventBridge Scheduler use the specified timezone. Ensure your `schedule_expression` times align with your desired timezone.

5. **Testing**: Test your schedules in a non-production environment first to ensure they scale as expected.

## IAM Permissions Created

The module creates an IAM role with the following permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "lambda:PutFunctionScalingConfig"
      ],
      "Resource": "arn:aws:lambda:region:account-id:function:function-name:*"
    }
  ]
}
```

## Troubleshooting

### Schedules Not Firing

1. Verify the schedule expression is correct using the [cron expression syntax](https://docs.aws.amazon.com/scheduler/latest/UserGuide/managing-schedule-groups.html)
2. Check that the IAM role has proper permissions
3. Ensure the Lambda function exists and the name is correct
4. Verify the timezone is set correctly

### Scaling Not Applied

1. Verify the Lambda function has managed instances enabled
2. Check CloudWatch Logs for EventBridge Scheduler execution details
3. Verify the `qualifier` parameter matches your Lambda version

## Related Resources

- [AWS EventBridge Scheduler Documentation](https://docs.aws.amazon.com/scheduler/latest/UserGuide/what-is-scheduler.html)
- [Lambda Function Scaling Configuration API](https://docs.aws.amazon.com/lambda/latest/dg/API_PutFunctionScalingConfig.html)
- [Cron Expressions in EventBridge](https://docs.aws.amazon.com/scheduler/latest/UserGuide/managing-schedule-groups.html)
