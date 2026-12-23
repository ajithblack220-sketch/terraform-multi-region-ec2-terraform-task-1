
# Terraform Multi-Region EC2 Deployment

## Project Overview
This project deploys two Amazon Linux EC2 instances
in two different AWS regions using a single Terraform
configuration file.

## Technologies Used
- AWS EC2
- Terraform
- AWS CLI
- Git and GitHub

## AWS Regions

1. Mumbai - ap-south-1
2. US East (N. Virginia) - us-east-1

## Infrastructure Created
- 2 VPCs
- 2 Subnets
- 2 Security Groups
- 2 Linux EC2 Instances

## Terraform Commands

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform output
```

## Deployment Results

Both EC2 instances were successfully deployed
and verified in their respective AWS regions.

## Screenshots
See the screenshots folder for deployment evidence.

## Cleanup

```bash
terraform destroy
```
