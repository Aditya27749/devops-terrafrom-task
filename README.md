# AWS Custom VPC Architecture with Terraform

This project uses Terraform to provision a secure, custom AWS VPC architecture. It demonstrates how to create a multi-tier network and launch EC2 instances into specific subnets.

## Architecture Diagram & Details

1. **VPC**: A custom Virtual Private Cloud with a `10.0.0.0/16` CIDR block.
2. **Public Subnet (`10.0.1.0/24`)**: Connected to an **Internet Gateway**.
   - Contains a **Frontend EC2 Instance** running Amazon Linux 2023.
   - Automatically installs and starts an **Apache HTTP Server**.
   - Assigned a Public IP.
   - Protected by a Security Group allowing HTTP (80) and SSH (22) from the internet.
3. **Private Subnet (`10.0.2.0/24`)**: Connected to a **NAT Gateway**.
   - Contains a **Backend EC2 Instance** running Amazon Linux 2023.
   - Automatically installs and configures **MongoDB**.
   - No Public IP assigned.
   - Protected by a Security Group allowing MongoDB (27017) and SSH (22) *only* from the Frontend instance.

## Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/install) installed.
- AWS CLI configured with appropriate credentials (`aws configure`).

## Deployment Instructions

1. **Initialize Terraform:**
   Downloads necessary providers (like the AWS provider).
   ```bash
   terraform init
   ```

2. **Format and Validate Code:**
   Ensures the syntax is correct.
   ```bash
   terraform fmt
   terraform validate
   ```

3. **Preview Changes:**
   See exactly what Terraform plans to create.
   ```bash
   terraform plan
   ```

4. **Deploy Infrastructure:**
   Applies the configuration to your AWS account. Type `yes` when prompted.
   ```bash
   terraform apply
   ```

## Outputs

After a successful deployment, Terraform will output:
- `frontend_public_ip`: The public IP address of the Apache web server.
- `frontend_website_url`: A clickable link to test the Apache web server.
- `backend_private_ip`: The internal IP of the MongoDB instance.

## Clean Up

To avoid incurring unwanted AWS charges, make sure to destroy the resources when you are done testing.
```bash
terraform destroy
```
