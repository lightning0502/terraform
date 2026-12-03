# Public ALB : internet <-> public ALB <-> WEB ASG

# Load balancer 생성
resource "aws_lb" "public_load_balancer" {
    load_balancer_type = "application"
    name = "${local.readonly_name}-public-alb"
    internal = false # 인터넷 경계(트래픽) 설정
    security_groups = [ aws_security_group.public_aws_load_balancer.id ]

    # 관련 서브넷 -> subnet ID는 동적 생성이므로 하드코딩 불가 -> []로 감싸서 객체 추론
    subnets = [ for subnet_array in aws_subnet.public_subnet: subnet_array.id ]

    tags = {
        Name = "${local.readonly_name}-public-load-balancer"
    }
}

# load balancer가 주기적으로 WEB EC2 상태를 체크하는 설정
resource "aws_lb_target_group" "alb_target_web" {
    name = "${local.readonly_name}-alb-target-web"
    port = local.port_http_80
    protocol = "HTTP"
    target_type = "instance"
    vpc_id = aws_vpc.sun_vpc.id
    tags = {
        Name = "${local.readonly_name}-al"
    }

    health_check {
        enabled             = true      # health_check 사용 여부
        path                = "/health" # 체크하는 URL
        protocol            = "HTTP"
        matcher             = 200       # 정승 응답 코드값
        interval            = 30        # 체크 간격 (초)
        timeout             = 5         # 응답 대기 시간 (초)
        healthy_threshold   = 2         # 연속 몇번(2회) 성공해야 정상 상태로 인지
        unhealthy_threshold = 2         # 연속 몇번(2회) 실패해야 비정상 상태로 인지
    }
}


# port 80 request -> 전달, 리스너 구성
resource "aws_lb_listener" "public_http_80_listener" {
    port = local.port_http_80
    protocol = "HTTP"

    # arn(Amazon Resource Name) : 전체를 설명하는 리소스 구분자
    load_balancer_arn = aws_lb.public_load_balancer.arn

    # request -> ALB -> type forward(전달) -> WEB
    default_action {
        type = "forward" # redirect or 고정값 넣을 수 있음
        target_group_arn = aws_lb_target_group.alb_target_web.arn
    }
}



# load balancer가 주기적으로 WAS EC2 상태를 체크하는 설정
resource "aws_lb_target_group" "alb_target_was" {
    name        = "${local.readonly_name}-alb-target-was"
    port        = local.port_8000
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.sun_vpc.id
    tags = {
        Name = "${local.readonly_name}-alb-target-was"
    }

    health_check {
        enabled             = true      # health_check 사용 여부
        path                = "/health" # 체크하는 URL (WAS 헬스체크 경로에 맞게 조정)
        protocol            = "HTTP"
        matcher             = "200"     # 정상 응답 코드값
        interval            = 30        # 체크 간격 (초)
        timeout             = 5         # 응답 대기 시간 (초)
        healthy_threshold   = 2         # 연속 몇번(2회) 성공해야 정상 상태로 인지
        unhealthy_threshold = 2         # 연속 몇번(2회) 실패해야 비정상 상태로 인지
    }
}


# port 8000 request -> 전달, 리스너 구성 (리소스 이름 중복 해결!)
resource "aws_lb_listener" "internal_http_listener" {
    port     = local.port_8000
    protocol = "HTTP"

    # arn(Amazon Resource Name) : 전체를 설명하는 리소스 구분자
    # id : 리소스의 고유한 값
    load_balancer_arn = aws_lb.internal_aws_load_balancer.arn

    # request -> Internal ALB -> type forward(전달) -> WAS
    default_action {
        type             = "forward" # redirect or 고정값 넣을 수 있음
        target_group_arn = aws_lb_target_group.alb_target_was.arn
    }
}




# Internal ALB : WEB ASG <-> internal ALB <-> WAS ASG
resource "aws_lb" "internal_aws_load_balancer" {
    load_balancer_type = "application"
    name               = "${local.readonly_name}-internal-alb"
    internal           = true
    security_groups    = [ aws_security_group.sg_internal_aws_load_balancer.id ]

    # 내부용 ALB이므로 private_subnet_app으로 수정!
    subnets = [ for subnet_array in aws_subnet.private_subnet_app : subnet_array.id ]

    tags = {
        Name = "${local.readonly_name}-internal-load-balancer"
    }
}