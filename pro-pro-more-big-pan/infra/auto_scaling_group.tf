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

    # EC2 내용이 변경되거나, 버전이 변경되는 등의 교체 이슈가 발생한다면 == 트리거
    instance_refresh {
      # 이슈 발생시 -> 순차적 처리 -> (1개 생성 -> 1개 삭제)
      strategy = "Rolling"
      # 순차 교체 세부 조건
      preferences {
        # 최소 60% 성능 유지(기준 제시)
        min_healthy_percentage = 60
      }
    }

    dynamic "tag" {
        # 반복 내용이 추가된 (key-value 세트가 기존 3개에서 +2개 추가됨)
        # Map의 요소만큼 반복하라. merge()를 통해서 요소의 수가 3=>5로 증가
        # 일반 리소스에서 for_each 사용시 => 변수명은 each로 고정됨
        # dynamic에서 for_each 사용시 블록 이름은 기존 변수명으로 사용됨 => dynamic "tag"로 사용 => 변수명은 tag가 됨
        for_each = merge( local.common_tags, {
            Name = "${local.readonly_name}-ASG-WEB"
            Tier = "web"
        })

        # 반복 생성한 블록의 내부 내용 기술
        content {
            # 현재 반복중이 Map key, value
            key = tag.key
            value = tag.value
            # ASG가 생성하는 ec2에도 해당 태그르 적용할지 결정 요소
            propagate_at_launch = true
        }
    }
}


resource "aws_autoscaling_group" "asg_was" {
    name = "${local.readonly_name}-aws-autoscaling-group-was"

    desired_capacity = 2 # 첫 생성 시 이 값을 참조함
    min_size = 2 # 장애 발생 시 최소 배치
    max_size = 4 # 최대 배치

    # n개의 EC2는 각 subnet의 AZ별로 구성해야함
    vpc_zone_identifier = [ for subnet_array in aws_subnet.private_subnet_app: subnet_array.id ]

    # ALB target group 배치
    target_group_arns = [ aws_lb_target_group.alb_target_was.arn ]

    # health check type -> ELB(Elastic Load Balancing) 지정
    health_check_type = "ELB"

    # EC2 서버 구성 후 아래의 시간까지 체크를 유예함 -> 백엔드는 조금 더 보수적으로
    # health_check_grace_period = default == 300 (5min)

    # ASG에서 Ec2 구성 -> 런치 템플릿 활용 -> 필요시 찍어내듯이 구성
    launch_template {
      # 템플릿 참조 구성
      id = aws_launch_template.template_was.id
      version = "$Latest"
    }

    # EC2 내용이 변경되거나, 버전이 변경되는 등의 교체 이슈가 발생한다면 == 트리거
    instance_refresh {
      # 이슈 발생시 -> 순차적 처리 -> (1개 생성 -> 1개 삭제)
      strategy = "Rolling"
      # 순차 교체 세부 조건
      preferences {
        # 최소 60% 성능 유지(기준 제시)
        min_healthy_percentage = 60
      }
    }

    dynamic "tag" {
        # 반복 내용이 추가된 (key-value 세트가 기존 3개에서 +2개 추가됨)
        # Map의 요소만큼 반복하라. merge()를 통해서 요소의 수가 3=>5로 증가
        # 일반 리소스에서 for_each 사용시 => 변수명은 each로 고정됨
        # dynamic에서 for_each 사용시 블록 이름은 기존 변수명으로 사용됨 => dynamic "tag"로 사용 => 변수명은 tag가 됨
        for_each = merge( local.common_tags, {
            Name = "${local.readonly_name}-asg-was"
            Tier = "was"
        })

        # 반복 생성한 블록의 내부 내용 기술
        content {
            # 현재 반복중이 Map key, value
            key = tag.key
            value = tag.value
            # ASG가 생성하는 ec2에도 해당 태그르 적용할지 결정 요소
            propagate_at_launch = true
        }
    }
}

# ASG 적용 조건 선언 (CPU check 등...)
# resource "aws_autoscaling_policy" "asg_cpu_web" {

# }
# resource "aws_autoscaling_policy" "asg_cpu_was" {

# }