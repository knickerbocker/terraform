# AWS GovCloud Web Application Infrastructure (Terraform)

This project provisions the baseline AWS GovCloud infrastructure for a web application.  
It includes the following components:

- **VPC** with public, web (private), and DB subnets across multiple AZs  
- **Internet Gateway** and public route tables  
- **Application Load Balancer (ALB)** in the public subnets, listening on HTTPS (443)  
- **EC2 instance** (RedHat, `wpserver1`) in a private web subnet  
- **RDS PostgreSQL** instance (`RDS1`) in private DB subnets  
- **Route53 DNS record** pointing your domain name to the ALB  
- **Security Groups** with least-privilege rules  

---

## 📋 Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) v1.4+  
- AWS GovCloud account with proper permissions  
- An existing [Route53 Hosted Zone](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/hosted-zones-working-with.html)  
- An [ACM TLS Certificate](https://docs.aws.amazon.com/acm/latest/userguide/acm-overview.html) provisioned in GovCloud for your domain  
- AWS credentials set via environment variables, `~/.aws/credentials`, or SSO  

---

## ⚙️ Setup

1. **Clone the repository**:

```markdown
   ```bash
   git clone https://github.com/your-org/aws-govcloud-webapp.git
   cd aws-govcloud-webapp
```

2. **Edit terraform.tfvars with values for your environment**:

    ```markdown
    vpc_cidr            = "10.1.0.0/16"
    public_subnet_cidrs = ["10.1.0.0/24", "10.1.1.0/24"]
    wp_subnet_cidrs     = ["10.1.2.0/24", "10.1.3.0/24"]
    db_subnet_cidrs     = ["10.1.4.0/24", "10.1.5.0/24"]

    aws_region          = "us-gov-west-1"

    instance_type       = "t3a.micro"
    instance_ami        = "ami-xxxxxxxxxxxx" # Replace with valid RHEL AMI
    instance_hostname   = "wpserver1"
    instance_volume_size = 20

    db_instance_class   = "db.t3.micro"
    db_engine_version   = "11.22"
    db_name             = "RDS1"
    db_username         = "adminuser"
    db_password         = "ChangeMe123!"
    db_allocated_storage = 20

    alb_name            = "webapp-alb"
    alb_listener_port   = 443

    route53_zone_id     = "ZABCDEFGHIJKL"
    app_domain_name     = "app.company-govcloud.com"

    ```
    ⚠️ Do not store real production secrets in terraform.tfvars.
    Instead, use AWS Secrets Manager or SSM Parameter Store.

3. **Initialize Terraform**:

    `terraform init`

4. **Validate configuration**:

    `terraform validate`

5. **Preview changes**:

    `terraform plan`

6. **Apply changes**:

    `terraform apply`

7. **SSH part**

    `terraform output -raw ssh_private_key_pem > wpserver1.pem`
    `chmod 400 wpserver1.pem`


## 📤 Outputs

After terraform apply, Terraform will return:

    - alb_dns_name – DNS of the ALB
    - app_domain_name – Fully qualified domain name of the app
    - rds_endpoint – PostgreSQL connection endpoint
    - wpserver1_private_ip – Private IP of the EC2 instance

You can also run:

    `terraform output`

## 🔒 Security Notes

-EC2 instance is deployed in a private subnet (no direct Internet access).
-ALB handles public HTTPS traffic and forwards to the private EC2.
-Database is restricted to EC2 SG only.
-For production, consider:
    -Using Auto Scaling Groups (ASG) or ECS/EKS instead of a single EC2 instance
    -Multi-AZ RDS for high availability
    -WAF and Shield for additional security
    -Proper secret management

## 🧹 Cleanup

To destroy all resources:

    `terraform destroy`

