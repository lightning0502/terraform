# 목표
    - VPC, sub-net, Gateway 등을 사용하여 본격적인 네트워크 구성하기!
        - VPC                                   : 아파트 단지 (default, custom 가능) + CIDR은 규칙 지정을 통해 원하는 범위의 IP를 구성할 수 있다.

        - subnet                                : 101, 102... 동 + VPC를 작은 네트워크로 나눈 것
            [ IP 예약 ]
                x.x.x.0 -> 네트워크 주소
                x.x.x.1 -> AWS VPC router 주소
                x.x.x.2 -> AWS DNS server 주소
                x.x.x.3 -> 미래 사용을 위한 예약용 주소
                x.x.x.255 -> broadcast 주소
            - public
                1. 외부 인터넷과 직접 통신하며 게이트웨이 및 라우트 경로가 필요하고, 라우트 테이블과 연결 돼야함
                2. 통상적인 WEB + WAS + DB 기준, WEB 부분을 담당
                3. 웹기준 자원 : WEB server, ALB(로드밸런서), Bastion Host(private subnet 접속 용도), etc...
                    Internet <-> Internet Gateway <-> Route Table <-> public subnet <-> EC2
            - private
                1. 외부 인터넷과 격리되므로 외부에서 접속 불가 + 내부 통신만 가능한 안전지대
                2. NAT gateway를 통해 외부로 나가는 PULL 통신만 가능함
                3. 자원 : WAS + DB server, EKS(쿠버네티스의 워커 노드들), etc...
                    Internet <- NAT GW(only pull) <-> Route Table <-> private subnet <-> EC2 (WAS + DB 등) 
                        
        - EC2                                   : 1001호, 1002... 호
        - Internet gateway                      : 아파트 정문, VPC와 인터넷 세계의 관문 역할, public subnet에 위치한 자원과 데이터를 주고 받을 수 있음.

        - route table                           : 패킷 안내 표지판, 서브넷에 연결된 라우트 테이블이 0.0.0.0/0을 인터넷 게이트웨이로
                                                  안내해주기 때문에 그 서브넷이 퍼블릭 서브넷이 됨

        - securuty group                        : 각 세대에 현관문 보안장치 (출입 제어 -> 특정 포트만 들어오게(인/아웃 바운드))
        - NACL (Network Access Control List)    : 각 동/단지 출입 통제 (VPC 보안 계층)
        - NAT gateway                           : private subnet 위해 구성, s/w 유지 보수 및 업데이트를 위해 단방향 통신이(only pull) 가능한 고가 게이트웨이
            - AWS 쿠버네티스 사용 시 이미지는 AWS 내부의 ECR에서 관리하기 때문에 NAT가 필요없게 됨.
        


# Structure
    - pro-2/
        ├── .gitignore
        ├── README.md
        └── infra/
            ├── locals.tf
            ├── output.tf
            ├── provider.tf
            ├── variables.tf
            ├── version.tf
            └── vpc.tf


# 일반적인 구성
                   Internet
                      │
               Internet Gateway
                      │
              ┌─────────────────┐
              │ AWS Cloud (VPC) │
              │   10.0.0.0/16   │
              └─────────────────┘
                 │          │
        ┌────────┘          └────────┐
        │                            │
   Public Subnet               Private Subnet
    10.0.1.0/24                 10.0.2.0/24
        │                            │
     EC2(Web)                   EC2(DB, WAS)
        │                            │
    Public IP                    Private IP


# 게이트웨이를 포함한 패킷 이동
+-----------------------------------------------------------------------------------+
|                     AWS Cloud (ap-northeast-2 : 서울 region)                      |
|                      [ VPC: 10.0.0.0/16 ] ( 가상 네트워크 )                        |
|   +---------------------------------+       +----------------------------------+  |
|   | Public Subnet (10.0.1.0/24)     |       | Private Subnet (10.0.2.0/24)     |  |
|   | (외부 공개 구역)                 |        |    (내부 보안 구역)               |  |
|   |                                 |       |                                  |  |
|   |  [ ALB / Bastion / WEB ]        |       |  [ EKS Worker Node / DB, WAS ]   |  |
|   +---------------------------------+       +----------------------------------+  |
|                      |                                      |                     |
|                      |(직접 연결)                            |(NAT 통해 출구만 연결) |
|                      ▼                                      ▼                     |
|             [ Internet Gateway ]                  [ NAT Gateway(비쌈ㄷㄷ) ]        |
|                      |                                      |                     |
+----------------------+---------------------------------------+--------------------+
                       |                                      |
                       +------▶------[ 인터넷 ]-------◀------+


# 보안 / 방화벽 시스탬
            [ Internet / External ]
                       │
                       ▼
        ┌──────────────────────────────┐
        │       Subnet Boundary        │
        │   ┌──────────────────────┐   │
        │   │ Network ACL (NACL)   │ ⬅️ 1차 검문 (Stateless, 서브넷 단위)
        │   └──────────┬───────────┘   │
        │              │               │
        │              ▼               │
        │   ┌──────────────────────┐   │
        │   │ Security Group (SG)  │ ⬅️ 2차 검문 (Stateful, 인스턴스/ENI 단위)
        │   └──────────┬───────────┘   │
        │              │               │
        │              ▼               │
        │   ┌──────────────────────┐   │
        │   │     EC2 Instance     │ ⬅️ 최종 도착지
        │   └──────────────────────┘   │
        └──────────────────────────────┘