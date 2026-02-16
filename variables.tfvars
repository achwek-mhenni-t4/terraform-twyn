vpc_id = "vpc-00332b4aa30a9153e"
face_engine_ami   = ""
score_service_ami = ""
user_pool_name = "twyn-dev-users"
client_name = "twyn-dev-client"
db_username = ""
db_password = ""
lb-name        = "twyn"
environment = "dev"


private_subnet_ids = [
  "subnet-02732033fe0b9b298",
  "subnet-0d83cd78c2bfe1328",
  "subnet-047d56060876e5dea"
]

vpc_cidr = "10.0.0.0/16"

tags = {
  Project = "TWYN"
  Env     = "dev"
}
rate_limit  = 50
burst_limit = 100
table_name = "twyn-customers"
tier1_customers = ""
tier2_customers = ""
