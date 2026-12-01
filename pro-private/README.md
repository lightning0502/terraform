# 목표 시스템
VPC CIDR (10.0.0.0/16)

                                Internet
                                    ^
                                    |
                             [Internet Gateway]
                                    ^
                                    |
                              [Route Table]
                                    ^
                                    |
+----------------------------- VPC (10.0.0.0/16) -----------------------------+
|                                                                              |
|  Public Subnet (10.0.1.0/24)  ---(SSH)--->    Private Subnet (10.0.2.0/24)   |
|  ---------------------------                 ------------------------------  |
|           [ Web ]                                    [ WAS / DB ]            |
|    [ NAT Gateway + EIP ]                                  |                  |
|              |                                            |                  |
|              +-------------- outbound only <--------------+                  |
|                                                                              |
+------------------------------------------------------------------------------+


# 여러가지 자원 구성법
    AWS ━━> VPC ┏━━ Internet gateway -> public Route table -> public subnet -> EC2 (WEB) - SG (22, 80, 443) - Elastic IP
                ┣━━ NAT gateway -> private Route table -> private subnet -> EC2 (DB, WAS) - SG (22, 8000, 3306)
                ┗━━ RDS


# Structure
    pro-private/
        ┣━━ README.md
        ┣━━ .gitignore.md
        ┗━━ infra/
            ┣━━ version.tf
            ┠━━ provider.tf
            ┠━━ variables.tf
            ┠━━ vpc.tf              # 네트워크 구성
            ┠━━ ec2.tf              # EC2, AMI, Elastic IP
            ┠━━ security_group.tf   # 보안그룹
            ┗━━ output.tf