# Example Deployment

This folder contains a deployable example that uses the reusable `module/` component.

## Contents

- `main.tf` - Example Terraform configuration that creates a managed Lambda function and optional scheduled scaling.
- `variables.tf` - Variable definitions needed by this example.
- `outputs.tf` - Outputs from the example deployment.
- `lambda.py` - Example Lambda function code.
- `terraform.tfvars.example` - Sample variable values; copy this to `terraform.tfvars` and customize before deployment.

## How to deploy

1. Copy `terraform.tfvars.example` to `terraform.tfvars`:

```bash
cd example
copy terraform.tfvars.example terraform.tfvars
```

2. Edit `terraform.tfvars` and set your own values.

3. Run Terraform:

```bash
terraform init
terraform plan
terraform apply
```

## Notes

- The module source is set to `../module`, so this example deploys the reusable component from the local repository.
- No real secrets or production values are included in `terraform.tfvars.example`.
- If you want to disable scheduled scaling, set `enable_scheduled_scaling = false` in `terraform.tfvars`.
