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

### 5. Terraform Multi-Resource S3 Provisioning and Dependency Management

**Result: PASS — December 12, 2026**

#### Objective

Evaluate Terraform's ability to provision and manage multiple interdependent S3 resources against Floci using infrastructure requirements derived from the AGC Deployment Platform logging subsystem.

Architectural requirements are documented in [Logging Storage Architecture](docs/logging-storage-architecture.md).

#### Provisioned Infrastructure

| Bucket | Object keys |
|---|---|
| `agc-logging-storage-001` | `archives/`, `backups/`, `validations/` |
| `agc-logging-storage-002` | `archives/`, `backups/`, `validations/` |

Total managed resources: eight.

All six S3 objects were provisioned as zero-byte prefix markers.

#### Acceptance Test Results

| Test | Expected result | Result |
|---|---|---|
| Configuration validation | Valid configuration | PASS |
| Execution planning | Eight additions, no changes or destructions | PASS |
| Infrastructure provisioning | Eight resources created | PASS |
| Independent infrastructure verification | Two buckets and six zero-byte objects | PASS |
| Terraform state verification | Eight managed resource addresses | PASS |
| Idempotency verification | No infrastructure changes required | PASS |
| Infrastructure destruction | Eight resources destroyed | PASS |
| Independent destruction verification | No remaining buckets | PASS |
| Final Terraform state verification | No remaining managed resources | PASS |

All nine acceptance criteria were satisfied.

#### Dependency Management

Terraform successfully resolved implicit resource dependencies through references to bucket identifiers.

Observed behavior:

- Both S3 buckets were provisioned before their associated objects.
- Independent resources were processed concurrently.
- All six objects were destroyed before either bucket was destroyed.
- No explicit dependency declarations were required.

#### Controlled Execution Planning

Saved execution plans were adopted for both provisioning and destruction.

Provisioning:

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

Destruction:

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

Execution plans were reviewed before authorization and application.

Saved plans establish consistency between reviewed infrastructure changes and authorized execution. They do not provide transactional rollback or guarantee successful execution.

Saved execution plans must not be committed to version control.

#### Findings

- Floci successfully supported the complete lifecycle of multiple interdependent S3 resources managed by Terraform.
- Terraform correctly resolved resource dependencies during provisioning and destruction.
- Independent AWS CLI verification confirmed the expected infrastructure and zero-byte object sizes.
- Terraform configuration, recorded resource inventory, and actual infrastructure demonstrated consistency.
- Subsequent planning confirmed idempotency.
- All provisioned resources were removed, and final Terraform state contained no managed resources.

#### Scope Limitations

This experiment validates infrastructure provisioning and lifecycle management only.

Active-active writes, synchronization, redundancy across independent failure domains, integrity reconciliation, automated recovery, access control, and production operational restrictions remain unimplemented and untested.

Successful provisioning does not establish production readiness or complete AWS compatibility.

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