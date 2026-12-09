resource "aws_security_group" "nagios" {
  name        = "${local.nagios_name}-nagios-sg"
  description = "security group for nagios server"
  vpc_id      = aws_vpc.main.id
  ingress {
    description = "ssh from administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  ingress {
    description = "access nagios web interface from administrator"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  egress {
    description = "outbound traffic from nagios-server"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, {
    Name = "${local.nagios_name}-nagios-sg"
  })
}
resource "aws_security_group" "target" {
  name        = "${local.nagios_name}-target-sg"
  description = "security group for monitored target linux-server"
  vpc_id      = aws_vpc.main.id
  ingress {
    description = "ssh from administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description     = "NRPE checks from Nagios-server only"
    from_port       = 5666
    to_port         = 5666
    protocol        = "tcp"
    security_groups = [aws_security_group.nagios.id]
  }
  ingress {
    description     = "HTTP checks from Nagios-Server only"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.nagios.id]
  }
  ingress {
    description     = "ICMP echo requests from Nagios server"
    from_port       = 8
    to_port         = -1
    protocol        = "icmp"
    security_groups = [aws_security_group.nagios.id]
  }
  egress {
    description = "Outbound traffic from target machine"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, {
    Name = "${local.nagios_name}-target-sg"
  })
}
