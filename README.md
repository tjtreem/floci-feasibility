# Floci Feasibility Study

## Objective

Evaluate Floci as a local AWS emulation environment for developing and testing Internal Developer Platforms (IDPs) without incurring cloud infrastructure costs.

This study is independent of the AGC Deployment Platform and does not constitute a final architectural commitment.

## Environment

| Component | Version |
|---|---|
| Operating environment | WSL2 / Ubuntu 24.04 |
| Docker Engine | 29.10.1 |
| AWS CLI | 2.28.25 |
| Floci | 2.6.0 |
| Terraform | 1.17.3 |
| HashiCorp AWS provider | 6.75.0 |

Floci endpoint: `http://localhost:4566`

## Feasibility Results

### 1. Floci Installation and Startup

**Result: PASS**

- Successfully downloaded and launched the Floci container.
- Pinned the container image by digest.
- Verified successful startup.
- Restricted host port exposure to the loopback interface.
- Docker socket access intentionally excluded from initial testing.

### 2. Baseline Resource Consumption

**Result: PASS — idle workload only**

| Metric | Observed value |
|---|---|
| Floci memory consumption | 35.1 MiB |
| Floci CPU utilization | 0.19% |
| Startup duration | 1.068 seconds |

Resource consumption under more demanding workloads remains untested.

### 3. AWS CLI Compatibility

**Result: PASS**

Successfully verified:

- STS caller identity retrieval.
- S3 bucket creation and enumeration.
- S3 object upload and retrieval.
- Object integrity through matching SHA-256 checksums.
- Object and bucket removal.

IAM policy enforcement was disabled during testing.

### 4. Terraform S3 Resource Lifecycle

**Result: PASS — December 11, 2026**

| Test | Result |
|---|---|
| Provider installation | PASS |
| Provider version pinning | PASS |
| Configuration validation | PASS |
| Resource creation planning | PASS |
| Resource provisioning | PASS |
| Independent resource verification | PASS |
| Terraform state inspection | PASS |
| Idempotency verification | PASS |
| Resource destruction planning | PASS |
| Resource destruction | PASS |
| Independent destruction verification | PASS |
| Terraform state removal | PASS |

The standard HashiCorp AWS provider successfully managed the complete basic S3 bucket lifecycle against Floci using local Terraform state.

Resource creation completed in approximately one second.

All resources provisioned during this experiment were removed and their removal independently verified.

## Remaining Feasibility Tests

- Terraform remote state backend compatibility.
- Terraform state locking.
- ECR image publishing and retrieval.
- EKS and Kubernetes integration.
- Kubernetes application deployment.
- CI/CD integration.
- Argo CD integration.
- Backstage integration.
- Combined workload resource consumption.
- Failure recovery and persistence.

## Current Assessment

Floci has demonstrated sufficient compatibility to justify continued feasibility testing.

Successful emulation does not establish complete AWS compatibility, production readiness or equivalent security guarantees.

Final architectural decisions remain pending completion of the feasibility study.