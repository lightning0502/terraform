# Ver 1. infrastructure engineering 구축
    - terraform -> production AWS -> 3-tire 체제 -> multi AZ 추가 + 애플리케이션 로드밸런서 + auto-scaling group 추가 + RDS
    - SSM system manager 적용 -> EC2 접속 -> 드디어 pem.key 해제

    [ 특징 ]
        - 고가용성 : Application Load Balancer가 트래픽 분산 처리 -> 장애 대응함
        - 확장성 : 접속 증가/감소 -> EC2 개수 증감 -> 자동 관리하도록 구성 (Auto Scaling Group == 쿠버네티스 Replica 개념)
        - 불변 인프라 : EC2 구성 -> 런치 템플릿 반응 -> EC2 순차적 교체 -> 무중단 구성 (쿠버네티스 : 컨테이너 교체)
        - 로드 밸런싱 구성
            - client -> WEB
            - client -> Application load balancer(Elastic IP 연결) -> WEB 1 or WEB 2로 분산 처리 구현
            - ingress -> service -> pod (쿠버네티스)
                
    - 트래픽 중심 표현
        Internet (외부망, 퍼블릭, 인터넷)
            │
        Public ALB (EIP, 도메인, 퍼블릿 서브넷)
            │
        WEB Auto Scaling Group (ASG, 최소 2개 구성, 확장성 조건 명시, 최대 n개)
            ├─ WEB EC2 / AZ-a (가용영역-a -> 서브넷 a존)
            └─ WEB EC2 / AZ-c (가용영역-c -> 서브넷 c존)
            │
        Internal ALB (프라이빗 서브넷, web<->was, 로드밸런싱)
            │
        WAS Auto Scaling Group
            ├─ WAS EC2 / AZ-a
            └─ WAS EC2 / AZ-c
            │
        RDS MySQL Multi-AZ (고가용성, db 용량이 부족 -> 자동증가 설정-> AWS RDS 자동 처리, 활성화 하면 적용)
            ├─ Primary
            └─ Standby

    - 네트워크 중심 구조
        ap-northeast-2a               ap-northeast-2c
        ───────────────────────────────────────────────
        Public-A                       Public-C
        ├─ Public ALB                  ├─ Public ALB
        └─ NAT Gateway-A               └─ NAT Gateway-C

        App-Private-A                  App-Private-C
        ├─ WEB ASG                     ├─ WEB ASG
        ├─ Internal ALB                ├─ Internal ALB
        └─ WAS ASG                     └─ WAS ASG

        DB-Private-A                   DB-Private-C
        └─ RDS Primary/Standby         └─ RDS Primary/Standby

    - file information
        vpc.tf : VPC, subnet, igw, nat gateway, route table / AZ, ALB, RDS 연결
        security_group.tf : ALB, WEB, internal ALB, WAS, DB
        aws_load_balancer.tf
        auto_scaling_group.tf : 장애 발생시 대응 시나리오 및 조건 부여



# Ver 2. platform engineering (컨테이너 기반 + 쿠버네티스로 확장)
        - terraform -> Elastic Kubernetes Service -> Container -> deployment(컨테이너 수와 배포 관리) -> service -> ingress


# Ver 3. Devops (CI / CD)
        - Github -> Github-Action (CI) + ArgoCD (CD) -> Elastic Container Registry / Elastic Kubernetes Service 관여


# Ver 4. Obserability / Monitoring
        - 프로메테우스 or 그라파나 -> 매트릭 구성 -> 크리티컬 알림 -> 관제탑 구현 & 유지