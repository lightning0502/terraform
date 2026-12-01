# 목표
    Ver 1. infrastructure engineering 구축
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


    Ver 2. platform engineering (컨테이너 기반 + 쿠버네티스로 확장)
        - terraform -> Elastic Kubernetes Service -> Container -> deployment(컨테이너 수와 배포 관리) -> service -> ingress


    Ver 3. Devops (CI / CD)
        - Github -> Github-Action (CI) + ArgoCD (CD) -> Elastic Container Registry / Elastic Kubernetes Service 관여


    Ver 4. Obserability / Monitoring
        - 프로메테우스 or 그라파나 -> 매트릭 구성 -> 크리티컬 알림 -> 관제탑 구현 & 유지
