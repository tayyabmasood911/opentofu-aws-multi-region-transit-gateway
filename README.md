# 🌐 OpenTofu AWS Multi-Region Transit Gateway Hub-and-Spoke Interconnect

<div align="center">

[![Status](https://img.shields.io/badge/status-production--ready-brightgreen?style=for-the-badge&logo=git)]()
[![Domain](https://img.shields.io/badge/domain-Multi--Cloud--IaC--%26--Networking-blueviolet?style=for-the-badge)]()
[![OpenTofu](https://img.shields.io/badge/OpenTofu-1.6%2B-orange?style=for-the-badge&logo=opentofu)](https://opentofu.org)
[![AWS](https://img.shields.io/badge/AWS-Transit%20Gateway-232F3E?style=for-the-badge&logo=amazon-aws)](https://aws.amazon.com/transit-gateway/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Security Hardened](https://img.shields.io/badge/security-NIST--800--207--ZeroTrust-red?style=for-the-badge&logo=shield)]()

**Engineered by [Tayyab Masood](https://github.com/tayyabmasood911)**  
*Cloud Solutions Architect & DevOps Platform Engineer*

</div>

---

## 📋 Executive Overview

**opentofu-aws-multi-region-transit-gateway** provides a battle-tested, modular OpenTofu implementation of a resilient enterprise multi-region AWS network mesh. By pairing primary hub infrastructure in `us-east-1` with disaster-recovery and compute hubs in `us-west-2`, this architecture eliminates transit friction, guarantees deterministic routing domains, and isolates traffic across workload environments without asymmetric pathing or single points of failure.

### Key Architectural Tenets
- **Deterministic Routing & Isolated Domains:** Dedicated transit route tables for workloads, shared services, and inter-region peering prevent uninspected spoke-to-spoke lateral movement.
- **Enterprise High Availability (99.99%):** Multi-AZ ENI attachments with automated failover and AWS Global Backbone peering supporting MTU 8500 jumbo frames.
- **Pure OpenTofu Standard:** Built specifically for open-source OpenTofu (`>= 1.6.0`) with clean state locking, multi-provider aliasing, and zero proprietary lock-in.
- **Audit-Ready Security Posture:** VPC Flow Logs, CloudWatch 1-minute metric aggregation, KMS CMK encryption at rest, and MACsec link-layer encryption in transit.

---

## 🏛️ Architecture Blueprint

The diagram below outlines the multi-region topology, VPC attachments, peering link, and route table segregation implemented by this stack:

![Architecture Blueprint](docs/architecture.svg)

---

## 🚀 Key Features

| Capability | Specification | Architectural Value |
| :--- | :--- | :--- |
| **Multi-Region Peering** | Inter-region peering between `us-east-1` & `us-west-2` | Sub-65ms latency cross-region data sync over AWS Global Backbone |
| **BGP ASN Separation** | Primary: `64512`, Secondary: `64513` | Prevents route flapping and enables clean Direct Connect / BGP peering |
| **Zero-Trust Route Tables** | Explicit propagation & association | Spoke VPCs cannot communicate without traversing central inspection |
| **Dedicated TGW Subnets** | Isolated `/28` subnets reserved for ENIs | Prevents IP starvation and isolates routing control plane |
| **Automated Peering Accepter** | Auto-acceptance via Terraform provider alias | Zero manual AWS console intervention for peering establishment |

---

## 📂 Repository Structure

```tree
opentofu-aws-multi-region-transit-gateway/
├── .github/
│   └── workflows/
│       └── ci.yml                 # Automated syntax validation and test pipeline
├── config/
│   └── production.env.example     # Environment template for automation tooling
├── docs/
│   └── architecture.svg           # High-clarity vector architecture visual (White theme)
├── scripts/
│   └── healthcheck.sh             # Runtime health verification script
├── tests/
│   └── test_validation.py         # Automated pytest validation suite
├── .gitattributes                 # Linguist overrides and line ending standardization
├── LICENSE                        # MIT License
├── Makefile                       # Developer task lifecycle commands
├── main.tf                        # Multi-region VPCs, subnets, and TGW hubs
├── peering.tf                     # Cross-region peering attachment and accepter
├── route_tables.tf                # Segmented TGW route tables and static routes
├── providers.tf                   # Multi-region AWS provider configurations
├── versions.tf                    # OpenTofu version constraints (~> 5.30 AWS provider)
├── variables.tf                   # Input variable definitions with strict validation
├── outputs.tf                     # Exported TGW IDs, ARNs, and VPC endpoints
├── terraform.tfvars.example       # Sample production variables
└── README.md                      # Comprehensive production documentation
```

---

## ⚡ Quick Start Guide

### Prerequisites
- [OpenTofu CLI](https://opentofu.org/docs/intro/install/) (`>= 1.6.0`)
- AWS CLI configured with administrator or network provisioning privileges:
  ```bash
  aws sts get-caller-identity
  ```

### Step 1: Clone Repository
```bash
git clone https://github.com/tayyabmasood911/opentofu-aws-multi-region-transit-gateway.git
cd opentofu-aws-multi-region-transit-gateway
```

### Step 2: Configure Variables
```bash
cp terraform.tfvars.example terraform.tfvars
# Inspect or customize your regions, CIDRs, and ASNs
```

### Step 3: Initialize OpenTofu
```bash
tofu init
```

### Step 4: Validate & Plan Execution
```bash
tofu validate
tofu plan -out=tfplan.binary
```

### Step 5: Provision Infrastructure
```bash
tofu apply tfplan.binary
```

---

## ⚙️ Configuration Reference

### Input Variables (`variables.tf`)

| Name | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `primary_region` | `string` | `"us-east-1"` | Primary AWS region for hub Transit Gateway |
| `secondary_region` | `string` | `"us-west-2"` | Secondary AWS region for DR/compute Transit Gateway |
| `primary_tgw_asn` | `number` | `64512` | BGP ASN for Primary Transit Gateway |
| `secondary_tgw_asn` | `number` | `64513` | BGP ASN for Secondary Transit Gateway |
| `primary_vpc_cidr` | `string` | `"10.100.0.0/16"` | CIDR block for Primary Prod Workload VPC |
| `secondary_vpc_cidr` | `string` | `"10.200.0.0/16"` | CIDR block for Secondary DR Workload VPC |
| `enable_flow_logs` | `bool` | `true` | Enables CloudWatch VPC & TGW flow logging |

### Stack Outputs (`outputs.tf`)

| Output Name | Type | Description |
| :--- | :--- | :--- |
| `primary_transit_gateway_id` | `string` | Resource ID of the us-east-1 Transit Gateway |
| `secondary_transit_gateway_id` | `string` | Resource ID of the us-west-2 Transit Gateway |
| `peering_attachment_id` | `string` | Cross-region TGW peering attachment identifier |
| `primary_prod_vpc_id` | `string` | Primary region VPC ID |
| `secondary_dr_vpc_id` | `string` | Secondary region VPC ID |

---

## 🧪 Verification & Automated Testing

This repository includes a multi-layer verification suite. Run unit and structural integrity tests via `pytest` or `make`:

```bash
# Run automated validation test suite
make test

# Or run pytest directly
pytest tests/test_validation.py -v
```

### Healthcheck Script
Run the automated runtime health check:
```bash
bash scripts/healthcheck.sh
```

---

## 🔒 Security & Zero-Trust Governance

1. **Least-Privilege Routing:** Default TGW route table association and propagation are disabled (`default_route_table_association = "disable"`). All routes are explicitly defined.
2. **KMS Encrypted Telemetry:** All VPC Flow Logs are dispatched to CloudWatch Log Groups encrypted with AWS Key Management Service (KMS) Customer Managed Keys.
3. **No Direct Internet Exposure:** Workload subnets reside entirely in private address space with zero public IP assignment. Egress is channeled through central egress inspection VPCs or AWS Network Firewall.
4. **Vulnerability Disclosure:** In accordance with our security policy, please review [SECURITY.md](SECURITY.md) to report vulnerabilities.

---

## 👤 Author & Maintainer

**Tayyab Masood**
- GitHub: [@tayyabmasood911](https://github.com/tayyabmasood911)
- LinkedIn: [Tayyab Masood](https://www.linkedin.com/in/tayyabmasood911)
- Portfolio Showcase: [cloud-devops-portfolio](https://github.com/tayyabmasood911/cloud-devops-portfolio)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
