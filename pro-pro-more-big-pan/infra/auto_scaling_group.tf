# ASG 적용 대상 선언 : WEB, WAS
resource "aws_autoscaling_group" "asg_web" {
    name = "${local.readonly_name}-aws-autoscaling-group-web"

    desired_capacity = 2 # 첫 생성 시 이 값을 참조함
    min_size = 2 # 장애 발생 시 최소 배치
    max_size = 4 # 최대 배치

    # n개의 EC2는 각 subnet의 AZ별로 구성해야함
    vpc_zone_identifier = [ for subnet_array in aws_subnet.private_subnet_app: subnet_array.id ]

    # ALB target group 배치
    target_group_arns = [ aws_lb_target_group.alb_target_web.arn ]

    # health check type -> ELB(Elastic Load Balancing) 지정
    health_check_type = "ELB"

    # EC2 서버 구성 후 아래의 시간까지 체크를 유예함
    health_check_grace_period = 180 # == 3min, default == 300 (5min)

    # ASG에서 Ec2 구성 -> 런치 템플릿 활용 -> 필요시 찍어내듯이 구성
    launch_template {
      # 템플릿 참조 구성
      id = aws_launch_template.template_web.id
      version = "$Latest"
    }
}
# resource "aws_autoscaling_group" "asg_was" {
#     name = "${local.readonly_name}-aws-autoscaling-group-was"
# }

# ASG 적용 조건 선언 (CPU check 등...)
# resource "aws_autoscaling_policy" "asg_cpu_web" {

# }
# resource "aws_autoscaling_policy" "asg_cpu_was" {

# }