# Stage 2 consumes network IDs and the database URL exported by stage 1.
# The local backend is simple for an in-person workshop; teams normally use a
# secured remote backend to share state and coordinate locking.
data "terraform_remote_state" "network" {
  backend = "local"

  config = {
    path = "${path.module}/../01-network-database/terraform.tfstate"
  }
}
