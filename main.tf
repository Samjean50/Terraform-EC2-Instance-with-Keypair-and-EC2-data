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