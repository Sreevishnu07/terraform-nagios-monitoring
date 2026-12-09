# AWS Nagios Monitoring Infrastructure

**One machine watches. Another one gets watched.**

A small AWS monitoring environment provisioned with Terraform. It deploys a Nagios server and a separate Linux target, then wires them together so host, HTTP, load and disk checks travel over the VPC's private addresses.

## What gets built?

- **VPC** — `10.20.0.0/16` with DNS support and hostnames enabled.
- **Public subnet** — `10.20.1.0/24` in `ap-south-1a`, with an Internet Gateway route.
- **Nagios server** — Ubuntu 22.04 EC2 instance at `10.20.1.10`.
- **Monitored target** — Ubuntu 22.04 EC2 instance at `10.20.1.20`, running Apache and NRPE.
- **Monitoring checks** — PING, HTTP, NRPE Load and NRPE Disk.
- **Bootstrap** — separate first-boot scripts install and configure Nagios and the target services.

## Architecture

```text
                         Administrator
                         (var.my_ip)
                              |
                       SSH / Nagios UI
                              |
                  +-----------v-----------+
                  |     AWS VPC           |
                  |     10.20.0.0/16      |
                  |                       |
                  |  Public subnet        |       Internet Gateway
                  |  10.20.1.0/24         |---------------> Internet
                  |  ap-south-1a          |
                  |                       |
                  |  +-----------------+  |
                  |  | Nagios server   |  |
                  |  | 10.20.1.10      |  |
                  |  +--------+--------+  |
                  |           |           |
                  |     Private-IP checks |
                  |   PING / HTTP / NRPE  |
                  |           |           |
                  |  +--------v--------+  |
                  |  | Target server   |  |
                  |  | 10.20.1.20      |  |
                  |  +-----------------+  |
                  +-----------------------+
```

## The decisions behind the setup

**Monitor over the inside address.** Nagios checks the target at `10.20.1.20`, not through its public IP. That keeps the monitoring path inside the VPC and makes the intended communication path explicit.

**Separate roles, separate security groups.** The Nagios server has its own security group for administrator access. The target accepts NRPE (`5666`), HTTP (`80`) and ICMP checks from the Nagios security group rather than from arbitrary internet addresses. Administrator SSH should be restricted to `var.my_ip` on both instances.

**Keep the first version deliberately small.** This implementation uses one public subnet in one Availability Zone and two EC2 instances. Both instances currently receive public IPs; the target is not in a private subnet. A hardened next step would move the target into a private subnet, remove its public IP, and use Systems Manager Session Manager or a controlled access path for administration.

**Make the setup reproducible.** Terraform creates the network, instances, key pair and security groups. `templatefile()` passes the fixed private addresses into separate first-boot scripts. The scripts install the required packages, write the Nagios host/service definitions, configure NRPE's allowed host and start the services.

## Checks being watched

| Check | What it tells you |
|---|---|
| PING | Whether the target responds to ICMP |
| HTTP | Whether the target's Apache endpoint responds |
| NRPE Load | Linux load through the NRPE agent |
| NRPE Disk | Disk usage through the NRPE agent |

The host definition allows up to three check attempts before Nagios treats the host state as hard. This gives transient failures a chance to recover before the state is escalated.

## Project structure

```text
terraform-nagios-monitoring/
├── compute.tf
├── data.tf
├── locals.tf
├── network.tf
├── outputs.tf
├── provider.tf
├── security.tf
├── variables.tf
├── nagios-bootstrap.sh
├── target-bootstrap.sh
├── .gitignore
└── .terraform.lock.hcl
```

## Deploy

### Prerequisites

- Terraform `>= 1.6.0`
- AWS CLI credentials configured for an account with permission to create VPC, networking, security-group, key-pair and EC2 resources
- An SSH public key file
- Your public IP in CIDR notation, usually `/32`

Create a local `terraform.tfvars` file (it is intentionally not committed):

```hcl
environment     = "dev"
my_ip           = "YOUR_PUBLIC_IP/32"
public_key_path = "/absolute/path/to/your/public-key.pub"
```

The project defaults to `ap-south-1` and `t3.micro`. Change the defaults or supply `aws_region` and `instance_type` in `terraform.tfvars` when needed.

### Apply

```bash
git clone https://github.com/Sreevishnu07/terraform-nagios-monitoring.git
cd terraform-nagios-monitoring
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Get the dashboard URL and instance addresses:

```bash
terraform output -raw nagios_dashboard_url
terraform output
```

The dashboard is exposed over HTTP at `/nagios`; HTTPS is not configured in this project.

## A few honest boundaries

- This is a single-AZ monitoring lab, not a highly available Nagios deployment.
- The monitored target currently sits in the public subnet and receives a public IP, even though Nagios uses its private IP for checks.
- Restrict the target security group's SSH ingress to `var.my_ip` before deploying; do not leave administrative SSH open to `0.0.0.0/0`.
- The Nagios web interface uses HTTP. Add TLS and a stronger access layer before exposing it beyond a controlled lab environment.
- Terraform state and local variable files should stay out of Git; keep `.terraform.lock.hcl` committed.

## Clean up

When finished, remove the resources created by this project:

```bash
terraform destroy
```

---

**Maintained by [Vishnu](https://github.com/Sreevishnu07)**
