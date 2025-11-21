resource "aws_db_instance" "db" {
  identifier        = "mydb"
  allocated_storage = 20
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.t3.micro"
  username          = "sakshith"
  password          = "Sakshith123"
  port               = 3306
  db_subnet_group_name = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [aws_security_group.db-sg.id]
  skip_final_snapshot = true
}

resource "aws_db_subnet_group" "db_subnets" {
  name       = "db-subnet-group"
  subnet_ids = [aws_subnet.private-app1.id, aws_subnet.private-app2.id]
  tags = {
    Name = "db-subnet-group"
  }
}