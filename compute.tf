resource "aws_key_pair" "main" {
  key_name   = "${local.nagios_name}-key"
  public_key = file(var.public_key_path)
  tags = merge(local.common_tags, {
    Name = "${local.nagios_name}-key"
  })
}
resource "aws_instance" "nagios" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.monitoring.id
  vpc_security_group_ids      = [aws_security_group.nagios.id]
  key_name                    = aws_key_pair.main.key_name
  private_ip = local.nagios_private_ip
  associate_public_ip_address = true
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }
  user_data = templatefile("${path.module}/nagios-bootstrap.sh", {
    target_private_ip = local.target_private_ip
  })
  tags = merge(local.common_tags, {
    Name = "${local.nagios_name}-server"
    Role = "Nagios-Monitoring"
  })
}
resource "aws_instance" "target" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.monitoring.id
  vpc_security_group_ids      = [aws_security_group.target.id]
  key_name                    = aws_key_pair.main.key_name
  private_ip = local.target_private_ip
  associate_public_ip_address = true
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }
  user_data = templatefile("${path.module}/target-bootstrap.sh", {
    nagios_private_ip = local.nagios_private_ip
  })
  tags = merge(local.common_tags, {
    Name = "${local.nagios_name}-target-01"
    Role = "Monitored Host"
  })
}