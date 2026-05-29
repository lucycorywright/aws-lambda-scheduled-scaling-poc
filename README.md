# Lambda Managed Instances with Scheduled Scaling

This Terraform project provisions Lambda managed instances with optional scheduled scaling using Amazon EventBridge Scheduler.

## Project Structure

```
.
├── example/                         # Deployable example using the reusable module
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── lambda.py
│   └── terraform.tfvars.example
├── module/                          # Reusable scheduled scaling module
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── README.md
├── EXAMPLES.md
├── QUICKSTART.md
└── README.md                        # This file
```

## Prerequisites

- AWS Account with appropriate IAM permissions
- Terraform >= 1.0
- AWS CLI configured with profile named "adfs"
- VPC, subnets, and security groups already created

## Getting Started

### 1. Clone or Download This Project

Download the project to your local machine.

### 2. Configure Variables

Edit `example/terraform.tfvars.example` to match your environment, then save a copy as `terraform.tfvars` inside the `example/` folder.

```hcl
aws_region = "us-east-1"
aws_profile = "adfs"

lambda_function_name   = "your-lambda-function-name"
capacity_provider_name = "your-capacity-provider-name"

# Your VPC configuration
subnet_ids       = ["subnet-xxxxxxxxxxxx"]
security_group_ids = ["sg-xxxxxxxxxxxx"]

instance_types = ["c6i.2xlarge", "c7i.2xlarge"]
architectures  = ["x86_64"]

# Lambda configuration
lambda_memory_size = 4096
lambda_runtime     = "python3.14"
lambda_handler     = "lambda.handler"

# Scheduled scaling configuration
enable_scheduled_scaling = true
scheduler_timezone       = "UTC"

scaling_schedules = [
  # Define your scaling schedules here
]

tags = {
  Project     = "Lambda-Managed-Instances"
  Environment = "POC"
}
```

### 3. Review and Plan

```bash
terraform init
terraform plan
```

Review the planned changes to ensure they match your expectations.

### 4. Deploy

```bash
terraform apply
```

Confirm when prompted. The deployment will:
- Create the Lambda function with managed instances
- Create EventBridge Scheduler resources if `enable_scheduled_scaling = true`
- Create the necessary IAM roles and policies

### 5. Verify Deployment

```bash
terraform output
```

This will display the created resources including:
- Lambda function name and ARN
- Capacity provider ARN
- Scheduler role ARN (if scheduled scaling enabled)
- Created schedule names

## Configuration Options

### Lambda Configuration

Customize your Lambda function settings in `terraform.tfvars`:

```hcl
lambda_function_name   = "my-lmi-function"
lambda_memory_size     = 4096                # Memory in MB
lambda_runtime         = "python3.14"        # Runtime version
lambda_handler         = "lambda.handler"    # Handler path
lambda_publish         = true                # Publish new versions
```

### Capacity Provider Settings

Configure the capacity provider and instance types:

```hcl
capacity_provider_name = "my-capacity-provider"
instance_types         = ["c6i.2xlarge", "c7i.2xlarge"]
architectures          = ["x86_64"]

execution_environment_memory_gib_per_vcpu  = 4.0
per_execution_environment_max_concurrency  = 10

capacity_provider_scaling_config = {
  scaling_mode = "Auto"
}
```

### Scheduled Scaling Configuration

Define multiple scaling schedules to match your traffic patterns:

```hcl
enable_scheduled_scaling = true
scheduler_timezone       = "US/Eastern"  # Using Eastern timezone

scaling_schedules = [
  {
    # Scale up at 8 AM for peak hours
    name                        = "scale-up-morning"
    description                 = "Scale up before peak traffic"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 100
    max_execution_environments  = 1000
  },
  {
    # Scale down at 6 PM after peak hours
    name                        = "scale-down-evening"
    description                 = "Scale down after peak traffic"
    schedule_expression         = "cron(0 18 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 20
  },
  {
    # Deactivate at 10 PM during off-peak hours
    name                        = "deactivate-night"
    description                 = "Deactivate during off-peak hours"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  },
  {
    # Reactivate at 7 AM before peak hours
    name                        = "reactivate-morning"
    description                 = "Reactivate before peak hours"
    schedule_expression         = "cron(0 7 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 20
  }
]
```

## Common Use Cases

### Use Case 1: Peak Hour Scaling

Scale up before your busiest hours and scale down after:

```hcl
enable_scheduled_scaling = true
scaling_schedules = [
  {
    name                        = "scale-up"
    description                 = "9 AM UTC"
    schedule_expression         = "cron(0 9 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 200
    max_execution_environments  = 2000
  },
  {
    name                        = "scale-down"
    description                 = "5 PM UTC"
    schedule_expression         = "cron(0 17 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 100
  }
]
```

### Use Case 2: Disable at Nights and Weekends

Completely deactivate during off-peak times:

```hcl
enable_scheduled_scaling = true
scaling_schedules = [
  {
    name                        = "deactivate-weekends"
    description                 = "Saturday midnight"
    schedule_expression         = "cron(0 0 ? * SAT *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  },
  {
    name                        = "reactivate-monday"
    description                 = "Monday 6 AM"
    schedule_expression         = "cron(0 6 ? * MON *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 500
  }
]
```

### Use Case 3: Gradual Scaling Throughout the Day

Multiple schedules for fine-grained control:

```hcl
enable_scheduled_scaling = true
scaling_schedules = [
  {
    name                        = "off-peak-night"
    description                 = "10 PM - 6 AM: Minimal"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 5
    max_execution_environments  = 50
  },
  {
    name                        = "morning-ramp"
    description                 = "6 AM: Start ramping up"
    schedule_expression         = "cron(0 6 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 200
  },
  {
    name                        = "peak-morning"
    description                 = "9 AM - 12 PM: Peak"
    schedule_expression         = "cron(0 9 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 200
    max_execution_environments  = 1000
  },
  {
    name                        = "afternoon-scale"
    description                 = "1 PM - 5 PM: High load"
    schedule_expression         = "cron(0 13 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 150
    max_execution_environments  = 800
  },
  {
    name                        = "evening-scale-down"
    description                 = "5 PM: Scale down"
    schedule_expression         = "cron(0 17 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 50
    max_execution_environments  = 300
  }
]
```

## Terraform Commands

### Initialize Terraform

```bash
terraform init
```

### Plan Changes

```bash
terraform plan
terraform plan -out=tfplan
```

### Apply Changes

```bash
terraform apply
terraform apply tfplan
```

### Destroy Resources

```bash
terraform destroy
```

### View Outputs

```bash
terraform output
terraform output scheduler_role_arn
terraform output scaling_schedule_names
```

### Refresh State

```bash
terraform refresh
```

## Monitoring and Troubleshooting

### View EventBridge Scheduler Details

```bash
# List all schedules
aws scheduler list-schedules --region us-east-1

# Get details of a specific schedule
aws scheduler get-schedule --name poc_lambda_function-scale-up-morning --region us-east-1
```

### Check CloudWatch Logs

EventBridge Scheduler execution details are available in CloudWatch:

```bash
# View EventBridge Scheduler logs
aws logs tail /aws/scheduler/poc_lambda_function-scale-up-morning --follow
```

### Verify IAM Permissions

Check that the EventBridge Scheduler role has proper permissions:

```bash
aws iam get-role --role-name poc_lambda_function-scheduler-role
aws iam list-role-policies --role-name poc_lambda_function-scheduler-role
```

### Test a Schedule Manually

Use AWS CLI to manually invoke PutFunctionScalingConfig:

```bash
aws lambda put-function-scaling-config \
  --function-name poc_lambda_function \
  --qualifier '$LATEST.PUBLISHED' \
  --function-scaling-config MinExecutionEnvironments=100,MaxExecutionEnvironments=1000 \
  --region us-east-1
```

## Important Notes

1. **First Lambda Version**: The Lambda function must have at least one published version before scheduled scaling can be applied. The module depends on the Lambda function being created first.

2. **Scaling Delays**: EventBridge Scheduler has a typical delay of a few seconds to minutes. Environments are provisioned/deprovisioned based on the schedule, but actual execution environment scaling responds to traffic patterns.

3. **Cost Optimization**: Setting `min_execution_environments = 0` and `max_execution_environments = 0` effectively disables the function without deleting it, which can save costs during off-peak hours. Remember to reactivate with a later schedule.

4. **Qualifier Parameter**: Use `"$LATEST.PUBLISHED"` for published versions. Using `"$LATEST"` targets the development version.

5. **Timezone**: All times in schedules are relative to the `scheduler_timezone` variable. Verify times are in the correct timezone.

## Customizing the Lambda Function

Update `lambda.py` with your actual function code:

```python
def handler(event, context):
    # Your Lambda code here
    print("Processing event:", event)
    
    return {
        "statusCode": 200,
        "message": "Success"
    }
```

After updating the code, run `terraform apply` to deploy the changes.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    AWS Account                          │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────────┐      ┌────────────────────────┐  │
│  │  AWS Lambda      │      │ EventBridge Scheduler  │  │
│  │ Managed Instance │◄─────┤                        │  │
│  │   (LMI)          │      │ - Scale-up schedules   │  │
│  │                  │      │ - Scale-down schedules │  │
│  └──────────────────┘      │ - Deactivation        │  │
│         ▲                  │                        │  │
│         │                  └────────────────────────┘  │
│         │                           ▲                  │
│         │                           │                  │
│         └───────PutFunctionScaling───┘ (via IAM role)  │
│             Config API                                 │
│                                                        │
│  ┌────────────────────────────────────────────────┐   │
│  │  IAM Role for EventBridge Scheduler            │   │
│  │  (Permission: lambda:PutFunctionScalingConfig) │   │
│  └────────────────────────────────────────────────┘   │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

## Additional Resources

- [AWS Lambda Managed Instances Documentation](https://docs.aws.amazon.com/lambda/latest/dg/api-details.html)
- [EventBridge Scheduler Documentation](https://docs.aws.amazon.com/scheduler/latest/UserGuide/what-is-scheduler.html)
- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Lambda Scaling Configuration API](https://docs.aws.amazon.com/lambda/latest/dg/API_PutFunctionScalingConfig.html)

## Support and Issues

For issues or questions:

1. Check the [AWS Lambda documentation](https://docs.aws.amazon.com/lambda/)
2. Review EventBridge Scheduler logs in CloudWatch
3. Verify IAM permissions are correctly configured
4. Test schedules manually using AWS CLI

## License

This project is provided as-is for demonstration purposes.
