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

    # 서버 구성 후 초기 작업 -> shell script 구성 (CICD가 없으므로 임의값)
    user_data = base64encode(  )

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
