# WEB EC2 -> ASG에 의해 초기 구성 + EC2 증가 시 사용
resource "aws_launch_template" "template_web" {
    # _prefix를 쓰면 hash값 붙더라고
    name_prefix = "${local.readonly_name}-template-web-"
    image_id = data.aws_ami.amazon_linux.id
    instance_type = local.ec2.t2.nano
    vpc_security_group_ids = [ aws_security_group.security_group_web.id ]

    # EC2 instance에 접속하는 방식 지정 (SSM) -> iam.tf (정책/권한 별 custom 구성 가능)
    iam_instance_profile {
        name = aws_iam_instance_profile.instance_profile.name
    }

    # 서버 구성 후 초기 작업 -> CICD가 없으므로 임의의 shell script 구성
    user_data = base64encode( templatefile("${path.module}/userdata-web.sh.tftpl",
        # terraform infra가 구성될 때 internal_alb_dns가 생성됨
        { internal_alb_dns = aws_lb.internal_aws_load_balancer.dns_name } # map type
    ))

    tag_specifications {
        resource_type = "instance"
        tags = merge( local.common_tags, {
            Name = "${local.readonly_name}-tmeplate-WEB"
            Tier = "web"
        })
    }

    # 생성 후 삭제
    lifecycle {
        create_before_destroy = true
    }
}


# WAS EC2 -> ASG에 의해 초기 구성 + EC2 증가 시 사용
resource "aws_launch_template" "template_was" {
    # _prefix를 쓰면 hash값 붙더라고
    name_prefix = "${local.readonly_name}-template-was-"
    image_id = data.aws_ami.amazon_linux.id
    instance_type = local.ec2.t3.micro
    vpc_security_group_ids = [ aws_security_group.security_group_was.id ]

    # EC2 instance에 접속하는 방식 지정 (SSM) -> iam.tf (정책/권한 별 custom 구성 가능)
    iam_instance_profile {
        name = aws_iam_instance_profile.instance_profile.name
    }

    # 서버 구성 후 초기 작업 + RDS 서비스를 통해서 동적으로 생성된 정보 전달
    user_data = base64encode(
        templatefile("${path.module}/userdata-was.sh.tftpl", {
            db_host = aws_db_instance.db_instance.address,
            db_port = aws_db_instance.db_instance.port,
            db_name = aws_db_instance.db_instance.db_name,
            db_user = aws_db_instance.db_instance.username
        }
    ))

    tag_specifications {
        resource_type = "instance"
        tags = merge( local.common_tags, {
            Name = "${local.readonly_name}-tmeplate-WAS"
            Tier = "was"
        })
    }

    # 생성 후 삭제
    lifecycle {
        create_before_destroy = true
    }
}