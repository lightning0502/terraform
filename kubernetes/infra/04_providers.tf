# 공급자
provider "aws" {
    region = local.default_seoul_region # ap-northeast-2

    default_tags {
      tags = local.common_tags
    }
}