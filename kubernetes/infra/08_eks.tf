# Elastic Kubernetes Service Cluster 생성부
resource "aws_eks_cluster" "main_cluster" {
    bootstrap_self_managed_addons = false # == 자동 관리 옵션 사용한다는 뜻
    name = local.cluster_name
    version = var.kubernetes_version

    # cluster IAM role
    role_arn = aws_iam_role.eks_cluster_role.arn

    # EKS 접근 권한 방식 설정
    access_config {
        # kubectl -> restAPI 활용
        authentication_mode = "API"

        # terraform으로 cluster를 생성한 IAM user / role에 최초 cluster 관리 권한 부여
        bootstrap_cluster_creator_admin_permissions = true
    }

    # EKS auto mode compute
    compute_config {
        
    }

    # kubernetes network
    kubernetes_network_config {
    
    }

    # storage
    storage_config {
    
    }

    # EKS VPC, API endpoint
    vpc_config {
        # subnet_ids = aws_subnet.private_subnet_app
        subnet_ids = values(aws_subnet.private_subnet_app)[*].id # for_each랑 같은 느낌
        
        # VPC 내부에서 private/public EKS API endpoint 접속을 허용하겠음
        endpoint_private_access = true
        endpoint_public_access = true

        # kubectl -> restAPI 호출될 때 어떤 CIDR Block을 허가할 것인지?
        public_access_cidrs = local.cluster_endpoint_public_access_cidr
    }

    # control plane log
    enabled_cluster_log_types = [
        "api",                  # API 요청
        "audit",                # 누가 어떤 작업을 수행했는가 기록
        "authenticator",        # AWS IAM 인증 처리        
        "controllerManager",    # Deployment, ReplicaSet 제어 > pod 수치/증감
        "scheduler"             # Pod가 어떤 node에 배치되는가 기록
    ]

    tags = {
        "Name" = local.cluster_name
    }

    # dependency
    depends_on = [
        aws_iam_role_policy_attachment.eks_cluster_attachment, # 권한 -> role 완성
        aws_iam_role_policy_attachment.eks_auto_cluster_attachment,  # 권한 -> role 완성
        aws_route_table_association.private_app_association, # 배포된 pod에 네트워크 구성 완료
        aws_cloudwatch_log_group.eks_log_group.eks # control plane log를 기록할 세팅 완료
    ]
}