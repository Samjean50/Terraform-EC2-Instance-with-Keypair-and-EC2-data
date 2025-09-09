# Terraform EC2 Instance With Keypair And User Data
This project provisions an EC2 instance using Terraform with the following features:

* Instance Type: t3.micro
* Automatically generated SSH key pair (private key downloadable)
* Security Group allowing inbound HTTP (port 80)
* User data script to install Apache web server
* Validation, planning, and cleanup steps included
* Reflections and challenges documented

## ✅ Step 1: Verify AWS CLI Installation and Authentication
```aws --version```

```aws-cli/2.26.2 Python/3.13.2 Windows/11 exe/AMD64```

![aws-cersion](images/aws-cli-installed.png)

#### Confirm identity:

```aws sts get-caller-identity```

![aws-cersion](images/confirm-authentication.png)

## ✅ Step 2: Project Setup
#### Create project directory:

```mkdir terraform-ec2-instance```

```cd terraform-ec2-instance```

![aws-cersion](images/1.png)

## ✅ Step 3: Complete Terraform Code (in main.tf)
```
provider "aws" {
  region = "eu-north-1"
}

# Security group with unique name
resource "aws_security_group" "sg" {
  name        = "allow_ssh_terraform_${formatdate("YYYYMMDDhhmmss", timestamp())}"
  description = "Allow SSH and HTTP"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Then define the instance that references the security group
resource "aws_instance" "example_instance" {
  ami           = "ami-0a716d3f3b16d290c"
  instance_type = "t3.micro"

  vpc_security_group_ids = [aws_security_group.sg.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo apt update -y
              sudo apt install apache2 -y
              echo '<h1>Hello from Terraform</h1>' | sudo tee /var/www/html/index.html
              EOF

  tags = {
    Name = "web-server"
  }
}

resource "aws_ami_from_instance" "my_custom_ami" {
  name               = "my-custom-ami"
  source_instance_id = aws_instance.example_instance.id
}
```
![aws-cersion](images/2.png)


## ✅ Step 4: Terraform Commands
#### Initialize
```terraform init```
![aws-cersion](images/3.png)

#### Validate
```terraform validate```
![aws-cersion](images/3.5.png)

#### Plan
```terraform plan```
![aws-cersion](images/4.5.png)

### Apply
```terraform apply```
![aws-cersion](images/4.png)
![aws-cersion](images/13.png)
![aws-cersion](images/14.png)
![aws-cersion](images/15.png)
![aws-cersion](images/16.png)
## ✅ Step 5: Web Server Verification
Visit the public IP output in your browser:

**http://<instance_public_ip>**
![aws-cersion](images/17.png)

## ✅ Step 6: Cleanup with Terraform Destroy
```terraform destroy```
![aws-cersion](images/18.png)
![aws-cersion](images/19.png)

