# RDS MySQL Multi-AZ

# DB subnet group
resource "aws_db_subnet_group" "db_subnet" {
    name = "${local.readonly_name}-db_subnet"
    subnet_ids = [ for subnet_array in aws_subnet.private_subnet_db: subnet_array.id ]
    tags = {
        Name = "${local.readonly_name}-PRIVATE-DB-SUBNET"
    }
}

# DB instance 생성
resource "aws_db_instance" "db_instance" {
    # 인스턴스 구분 값
    identifier = "${local.readonly_name}-db-instance"
    engine = "mysql" # oracle, aurora, etc...
    instance_class = "db.t3.micro" # spec
    allocated_storage = 20 # 저장공간 GB
    
    # 최대 자동 증가값 지정
    max_allocated_storage = 40

    storage_type = "gp3"
    storage_encrypted = true # 스냅샷 사용 시 암호화 설정

    db_name = "dbdbdib" # 초기 DB 이름
    username = "guest" # 관리자 이름

    # 초기 비번 설정 (AWS secret manager 사용)
    manage_master_user_password = true

    # DB 위치 + VPC, securety group, subnet
    multi_az = true # AZ-a -> primary, AZ-c -> second (장애 대응용)
    
    # public IP 설정
    publicly_accessible = false # WAS -> DB 구조이므로 private DB임

    # subnet group
    db_subnet_group_name = aws_db_subnet_group.db_subnet.name

    # security group
    vpc_security_group_ids = [ aws_security_group.security_group_rds.id ]

    # backup
    backup_retention_period = 7 # day
    backup_window = "03:00-04:00" # UTC 기준, 한국은 +9 필요

    # RDS patch timing
    maintenance_window = "sun:04:00-sun:05:00" # 백업 시간과 안 겹치게 설정해야함..

    # 삭제 방지 설정
    deletion_protection = false
    skip_final_snapshot = true # 스냅샷 관련, 7일동안 보관한다던디?

    # RDS 변경 시 즉시 반영 여부
    apply_immediately = true

    tags = {
        "Name" = "${local.readonly_name}-RDS-MySQL"
    }
}