# --- EC2 Instances for Web Tier ---
resource "aws_instance" "web1" {
  ami                         = "ami-0360c520857e3138f" #ami-0360c520857e3138f Amazon Linux 2 AMI (check region)
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public1.id
  vpc_security_group_ids      = [aws_security_group.web-sg.id]
  associate_public_ip_address = true
  key_name                    = "3-TIER-PROJECT" # Replace with your key pair

  tags = {
    Name = "nginx-web-server-1"
  }
}

resource "aws_instance" "web2" {
  ami                         = "ami-0360c520857e3138f"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public2.id
  vpc_security_group_ids      = [aws_security_group.web-sg.id]
  associate_public_ip_address = true
  key_name                    = "3-TIER-PROJECT"

  tags = {
    Name = "nginx-web-server-2"
  }
}
# --- Application Load Balancer for Web Tier ---
resource "aws_lb" "web-alb" {
  name               = "web-alb"
  internal           = false                      # <-- Internet-facing
  load_balancer_type = "application"
  security_groups    = [aws_security_group.web-sg.id] # <-- use ALB SG
  subnets            = [aws_subnet.public1.id, aws_subnet.public2.id] # must be public

  tags = {
    Name = "web-alb"
  }
}

# --- Target Group ---
resource "aws_lb_target_group" "web-tg" {
  name     = "web-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.vpc.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "web-tg"
  }
}

# --- Listener ---
resource "aws_lb_listener" "web-listener" {
  load_balancer_arn = aws_lb.web-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web-tg.arn
  }
}

# --- Attach EC2 Instances to Target Group ---
resource "aws_lb_target_group_attachment" "web-attach1" {
  target_group_arn = aws_lb_target_group.web-tg.arn
  target_id        = aws_instance.web1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "web-attach2" {
  target_group_arn = aws_lb_target_group.web-tg.arn
  target_id        = aws_instance.web2.id
  port             = 80
}



