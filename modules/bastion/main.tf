#############################################
# LOCAL VALUES
#############################################

locals {
  env = terraform.workspace

  name = "${var.project_name}-${local.env}-bastion"

  common_tags = {
    Environment = local.env
    Project     = var.project_name
  }
}

#############################################
# FETCH LATEST UBUNTU AMI
#############################################

data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#############################################
# SECURITY GROUP
#############################################

resource "aws_security_group" "bastion_sg" {
  name   = "${local.name}-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

#############################################
# EC2 INSTANCE (Ubuntu Bastion)
#############################################

resource "aws_instance" "bastion" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.bastion_sg.id]
  associate_public_ip_address = true

  key_name = var.key_name

  ##################################
  # USER DATA (Ubuntu commands)
  ##################################
  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y unzip curl

              # Install AWS CLI
              curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
              unzip awscliv2.zip
              ./aws/install

              # Install kubectl
              curl -LO "https://dl.k8s.io/release/v1.29.0/bin/linux/amd64/kubectl"
              chmod +x kubectl
              mv kubectl /usr/local/bin/
              EOF

  tags = merge(local.common_tags, {
    Name = local.name
  })
}