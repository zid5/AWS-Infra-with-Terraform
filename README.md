# AWS E-Commerce Server with Terraform

This Terraform project provisions an AWS EC2 instance for an e-commerce application.

The configuration creates:

- A VPC with DNS support and hostnames enabled
- A public subnet in `ap-southeast-2a`
- An internet gateway and public route table
- A security group allowing SSH, HTTP, and HTTPS
- An EC2 key pair
- A public EC2 instance running Ubuntu
- Docker and Docker Compose
- The application from `https://github.com/zid5/ecommerce-docker-nginx`

## Architecture

- VPC CIDR: `10.0.0.0/16`
- Public subnet CIDR: `10.0.1.0/24`
- Default region: `ap-southeast-2`
- Default availability zone: `ap-southeast-2a`
- Default instance type: `t3.micro`
- HTTP port: `80`
- HTTPS port: `443`
- SSH port: `22`

## Prerequisites

- Terraform 1.5 or later
- An AWS account
- AWS CLI credentials with permission to create VPC, EC2, key pair, and security group resources
- An SSH public/private key pair

Configure AWS credentials before deployment:

```powershell
aws configure
```

Create an SSH key pair if needed:

```powershell
ssh-keygen -t rsa -b 4096
```

## Deployment

1. Initialize the Terraform providers:

   ```powershell
   terraform init
   ```

2. Review the deployment plan:

   ```powershell
   terraform plan
   ```

3. Create the infrastructure:

   ```powershell
   terraform apply
   ```

4. Use the `http_url` or `instance_ip` output to access the server:

   ```powershell
   terraform output
   terraform output -raw http_url
   terraform output -raw instance_ip
   ```

The EC2 user-data script may take several minutes to install Docker, clone the application, and start its containers.

## SSH Access

The configuration references `C:\Users\sidha\.ssh\id_rsa.pub` for the EC2 public key.
Replace this path in `main.tf` with the public key path on the machine from which Terraform is run.

Connect using the Ubuntu AMI's default user:

```powershell
ssh -i C:\path\to\private_key ubuntu@<instance-ip>
```

## Variables

| Variable | Description | Default |
|---|---|---|
| `region` | AWS region | `ap-southeast-2` |
| `instance_type` | EC2 instance type | `t3.micro` |
| `ami_id` | Ubuntu AMI ID | `ami-02a81e6fef210ed9e` |
| `key_name` | AWS EC2 key pair name | `key_name` |

Example override:

```powershell
terraform apply -var="region=ap-southeast-2" -var="instance_type=t3.micro"
```

## Outputs

- `instance_ip`: Public IP address of the EC2 instance
- `http_url`: HTTP URL for the EC2 instance

## Cleanup

Destroy all resources created by this project:

```powershell
terraform destroy
```

## Security and State

- The EC2 security group currently allows SSH, HTTP, and HTTPS from every IPv4 address. Restrict SSH access to your IP address for real deployments.
- The EC2 configuration and application setup include environment values. Do not commit real credentials or secrets to Terraform files or version control.
- Terraform state can contain sensitive values. The repository `.gitignore` excludes `.terraform/`, `.terraform.lock.hcl`, `terraform.tfstate`, and `terraform.tfstate.backup`.
- Use a remote state backend and secret-management services for production deployments.
