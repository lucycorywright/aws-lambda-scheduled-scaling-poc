# Quick Start Guide: Lambda Managed Instances with Scheduled Scaling

This guide will get you up and running with Lambda managed instances and scheduled scaling in 5 minutes.

## Step 1: Prerequisites Check (1 min)

Verify you have:
- ✅ AWS Account with EC2, Lambda, and EventBridge Scheduler access
- ✅ Terraform installed (`terraform --version`)
- ✅ AWS CLI configured with "adfs" profile
- ✅ VPC, Subnet, and Security Group already created

If you need the VPC details:
```bash
# List your VPCs
aws ec2 describe-vpcs --region us-east-1

# List subnets
aws ec2 describe-subnets --region us-east-1 --query "Subnets[*].[SubnetId, AvailabilityZone]"

# List security groups
aws ec2 describe-security-groups --region us-east-1 --query "SecurityGroups[*].[GroupId, GroupName]"
```

## Step 2: Configure Your Environment (2 min)

Edit `terraform.tfvars` with your values:

```hcl
# Basic info
aws_region = "us-east-1"
aws_profile = "adfs"

# Unique names for your resources
lambda_function_name   = "my-app-lmi"
capacity_provider_name = "my-app-provider"

# Your VPC resources (from Step 1)
subnet_ids = ["subnet-xxxxxxxx"]
security_group_ids = ["sg-xxxxxxxx"]

instance_types = ["c6i.2xlarge"]  # One is fine to start
architectures  = ["x86_64"]

# Simple peak-hour scaling
enable_scheduled_scaling = true
scaling_schedules = [
  {
    name                        = "scale-up"
    description                 = "Scale up at 8 AM"
    schedule_expression         = "cron(0 8 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 10
    max_execution_environments  = 100
  },
  {
    name                        = "scale-down"
    description                 = "Scale down at 6 PM"
    schedule_expression         = "cron(0 18 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 2
    max_execution_environments  = 10
  }
]
```

## Step 3: Deploy (1 min)

```bash
# Initialize Terraform
terraform init

# Review what will be created
terraform plan

# Deploy! (type 'yes' when prompted)
terraform apply
```

## Step 4: Verify Deployment (1 min)

```bash
# See what was created
terraform output

# View your schedules
aws scheduler list-schedules --region us-east-1

# Test a schedule manually (optional)
aws lambda put-function-scaling-config \
  --function-name my-app-lmi \
  --qualifier '$LATEST.PUBLISHED' \
  --function-scaling-config MinExecutionEnvironments=10,MaxExecutionEnvironments=100 \
  --region us-east-1
```

## Done! 🎉

Your Lambda function now has scheduled scaling. The schedules will automatically adjust your function's capacity at the specified times.

---

## Common Next Steps

### Adjust Scaling Times
Edit the `schedule_expression` in `terraform.tfvars`:
- `cron(0 8 * * ? *)` = 8:00 AM UTC
- `cron(0 18 * * ? *)` = 6:00 PM UTC

See [EXAMPLES.md](EXAMPLES.md) for more patterns.

### Change Your Timezone
Add `scheduler_timezone` to `terraform.tfvars`:
```hcl
scheduler_timezone = "US/Eastern"  # Instead of UTC
```

### Add More Schedules
Add new objects to the `scaling_schedules` list:
```hcl
scaling_schedules = [
  # ... your existing schedules ...
  {
    name                        = "deactivate-night"
    description                 = "Deactivate at 10 PM"
    schedule_expression         = "cron(0 22 * * ? *)"
    qualifier                   = "$LATEST.PUBLISHED"
    min_execution_environments  = 0
    max_execution_environments  = 0
  }
]
```

### Update Scaling Values
Modify `min_execution_environments` and `max_execution_environments` to match your needs.

### Disable Scaling
To turn off scheduled scaling without deleting it:
```hcl
enable_scheduled_scaling = false
```

---

## Troubleshooting

### Error: "Lambda function not found"
Make sure:
1. The function name in `terraform.tfvars` matches exactly
2. The function has at least one published version

### Schedules not firing
1. Check the schedule was created:
   ```bash
   aws scheduler get-schedule --name my-app-lmi-scale-up --region us-east-1
   ```
2. Verify the IAM role has permissions:
   ```bash
   aws iam get-role --role-name my-app-lmi-scheduler-role
   ```

### Wrong timezone on schedules
EventBridge uses the timezone specified in `scheduler_terraform. Make sure it matches where your users are:
- UTC = Coordinated Universal
- US/Eastern = Eastern USA
- US/Pacific = West Coast USA
- Europe/London = UK
- Asia/Tokyo = Japan

---

## File Reference

| File | Purpose |
|------|---------|
| `terraform.tfvars` | Your configuration - edit this! |
| `main.tf` | Core infrastructure setup |
| `variables.tf` | Variable definitions |
| `outputs.tf` | Outputs (Lambda ARN, scheduler info) |
| `lambda.py` | Your Lambda function code |
| `modules/scheduled_scaling/` | Reusable scheduling module |
| `README.md` | Full documentation |
| `EXAMPLES.md` | More scaling pattern examples |

---

## Need Help?

1. **Check the full documentation**: See [README.md](README.md)
2. **More examples**: See [EXAMPLES.md](EXAMPLES.md)
3. **Module details**: See `modules/scheduled_scaling/README.md`
4. **AWS Docs**: 
   - [Lambda Managed Instances](https://docs.aws.amazon.com/lambda/latest/dg/api-details.html)
   - [EventBridge Scheduler](https://docs.aws.amazon.com/scheduler/)

---

## Cost Optimization Tips

- **Use rate-based deactivation**: Set min=0, max=0 during off-peak to save costs
- **Start conservative**: Begin with small min/max values and increase as needed
- **Monitor usage**: Use CloudWatch to see actual vs reserved capacity
- **Weekday targeting**: Create separate schedules for weekdays vs weekends

---

Happy Lambda scaling! 🚀
