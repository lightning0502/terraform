# 반복문 선언
locals {
    array_security_group = {
        web = {
            ingress = {
                ssh = {
                    port = local.port_ssh_22,
                    cidr = ["${local.all_cidr_ipv4}"]
                }

                http = {
                    port = local.port_http_80,
                    cidr = ["${local.all_cidr_ipv4}"]
                }

                # web -> was 진입 -> 방식 변경
                # tcp = {
                #     port = 8000,
                #     cidr = ["0.0.0.0/0"]
                # }
            }
        }

        was = {
            ingress = {
                ssh = {
                    port = local.port_ssh_22,
                    cidr = ["${local.all_cidr_ipv4}"]
                }
            }
        }

        db = {
            ingress = {
                # WEB -> DB
                ssh = {
                    port = local.port_ssh_22,
                    cidr = ["${local.all_cidr_ipv4}"]
                }
            }
        }
    }
}

# 보안 그룹 구성
resource "aws_security_group" "suncurity" {
    for_each = local.array_security_group
    # for_each -> { each.key = eacy.value }
    name_prefix = "${var.pem_key_name}-${each.key}-security-group"

    description = "[${upper(each.key)}] S.G!"

    # 소속 지정
    vpc_id = aws_vpc.sun_vpc.id

    # 동적 세팅 (inbound)
    dynamic "ingress" {
        for_each = each.value.ingress

        content {
            protocol = "tcp"
            from_port = ingress.value.port
            to_port = ingress.value.port
            cidr_blocks = ingress.value.cidr
        }
    }

    # outbound
    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = ["${local.all_cidr_ipv4}"]
    }
}

# WEB -> WAS role ( port 8000 open & access !)
resource "aws_security_group_rule" "rule_web_to_was" {
    type = "ingress"
    protocol = "tcp"
    from_port = local.port_web_to_was_8000
    to_port = local.port_web_to_was_8000

    source_security_group_id = aws_security_group.suncurity["web"].id
    security_group_id = aws_security_group.suncurity["was"].id
}

# WEB -> DB role ( port 3306 open & access !)
resource "aws_security_group_rule" "rule_was_to_db" {
    type = "ingress"
    protocol = "tcp"
    from_port = local.port_was_to_db_3306
    to_port = local.port_was_to_db_3306

    source_security_group_id = aws_security_group.suncurity["was"].id
    security_group_id = aws_security_group.suncurity["db"].id
}