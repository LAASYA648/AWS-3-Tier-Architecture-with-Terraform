resource "aws_instance" "bastion" {
  ami           = "ami-0360c520857e3138f" # Replace with latest Amazon Linux 2
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public1.id
  vpc_security_group_ids = [aws_security_group.bastion-sg.id]
  associate_public_ip_address = true
  key_name = "3-TIER-PROJECT" # Replace with your key name

  tags = {
    Name = "bastion-host"
  }
}


# Allocate and Attach Elastic IP to Bastion
resource "aws_eip" "bastion_eip" {
  instance = aws_instance.bastion.id

  tags = {
    Name = "bastion-eip"
  }
}