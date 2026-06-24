# Get latest Amazon Linux 2023 AMI automatically
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# Frontend EC2 Instance (Apache)
resource "aws_instance" "frontend" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Welcome to the Frontend Instance deployed by Terraform!</h1><p>Backend MongoDB connectivity is enabled.</p>" > /var/www/html/index.html
              EOF

  tags = {
    Name = "frontend-instance"
  }
}

# Backend EC2 Instance (MongoDB)
resource "aws_instance" "backend" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.backend_sg.id]

  # Note: The NAT Gateway must be active for this userdata to reach the internet and download MongoDB
  user_data = <<-EOF
              #!/bin/bash
              # Configure MongoDB Yum repository
              cat <<EOT > /etc/yum.repos.d/mongodb-org-7.0.repo
              [mongodb-org-7.0]
              name=MongoDB Repository
              baseurl=https://repo.mongodb.org/yum/amazon/2023/mongodb-org/7.0/x86_64/
              gpgcheck=1
              enabled=1
              gpgkey=https://www.mongodb.org/static/pgp/server-7.0.asc
              EOT
              
              dnf update -y
              dnf install -y mongodb-org
              
              # Allow MongoDB to listen on all interfaces so Frontend can reach it
              sed -i 's/bindIp: 127.0.0.1/bindIp: 0.0.0.0/' /etc/mongod.conf
              
              systemctl start mongod
              systemctl enable mongod
              EOF

  tags = {
    Name = "backend-instance"
  }
}
