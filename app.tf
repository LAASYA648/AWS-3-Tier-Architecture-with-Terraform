# App EC2 Instances (Private Subnets)

resource "aws_instance" "app1" {
  ami                         = "ami-0360c520857e3138f" # Amazon Linux 2
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.private-app1.id
  vpc_security_group_ids      = [aws_security_group.app-sg.id]
  associate_public_ip_address = false
  key_name                    = "3-TIER-PROJECT"

  tags = {
    Name = "app-server-1"
  }
}

resource "aws_instance" "app2" {
  ami                         = "ami-0360c520857e3138f"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.private-app2.id
  vpc_security_group_ids      = [aws_security_group.app-sg.id]
  associate_public_ip_address = false
  key_name                    = "3-TIER-PROJECT"

  tags = {
    Name = "app-server-2"
  }
}
# Internal Application Load Balancer (App Tier)
resource "aws_lb" "app_alb" {
  name               = "app-internal-alb"
  internal           = true                          # Internal ALB
  load_balancer_type = "application"
  security_groups    = [aws_security_group.app-sg.id] # Use App SG
  subnets            = [aws_subnet.private-app1.id, aws_subnet.private-app2.id]

  tags = {
    Name = "app-internal-alb"
  }
}
/*resource "aws_lb" "internal_alb" {
  name               = "internal-alb"
  internal           = true
  load_balancer_type = "application"
  subnets            = [private_subnet_1, private_subnet_2]
  security_groups    = [alb_sg]
}
resource "aws_lb_target_group" "app_tg" {
  name     = "app-tg"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}
resource "aws_lb_listener" "app_listener" {
  load_balancer_arn = aws_lb.internal_alb.arn
  port              = 3000
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}

 */
# Target Group for App Instances
resource "aws_lb_target_group" "app_tg" {
  name     = "app-tg"
  port     = 8080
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
    Name = "app-tg"
  }
}

# Listener for Internal ALB
resource "aws_lb_listener" "app_listener" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 8080
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}


# Attach App EC2s to Target Group

resource "aws_lb_target_group_attachment" "app_attach1" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.app1.id
  port             = 8080
}

resource "aws_lb_target_group_attachment" "app_attach2" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.app2.id
  port             = 8080
}
