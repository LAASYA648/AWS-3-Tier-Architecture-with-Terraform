# --- Elastic IP for NAT Gateway ---
resource "aws_eip" "nat-eip" {
    domain = "vpc"

  tags = {
    Name = "nat-eip"
  }
}

# --- NAT Gateway in Public Subnet ---
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat-eip.id
  subnet_id     = aws_subnet.public1.id  # NAT must be in a public subnet
  depends_on    = [aws_internet_gateway.igw]

  tags = {
    Name = "nat-gateway"
  }
}
