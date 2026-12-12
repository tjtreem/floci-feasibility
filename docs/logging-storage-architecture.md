# AGC Logging Storage Architecture

Date: December 12, 2026
Status: Provisional architectural decisions

## 1. Purpose

Establish and validate the infrastructure provisioning
requirements for the AGC Deployment Platform logging
subsystem using Terraform and Floci.

This exercise supports the eventual deployment of the
AGC Deployment Platform into AWS while allowing local
development and infrastructure verification without
production cloud costs.

## 2. Storage Responsibilities

PostgreSQL remains responsible for primary log
persistence and querying.

S3 object storage will support the following:

- Backups
- Historical log archives
- Validation and verification artifacts

S3 will complement existing persistence capabilities
rather than replace PostgreSQL.

## 3. Storage Architecture

The proposed production architecture will use two
dedicated S3 buckets in an active-active configuration.

Neither bucket will have operational priority over
the other.

Both buckets will maintain equivalent copies of the
required storage objects.

### 3.1 Naming Convention

- agc-logging-storage-001
- agc-logging-storage-002

Replacement buckets may receive incrementally assigned
identifiers to preserve resource identity and operational
history.

Production naming must account for AWS bucket name
uniqueness requirements.

### 3.2 Logical Storage Organization

Each bucket will contain the following object prefixes:

- backups/
- archives/
- validations/

Terraform will provision these prefixes as zero-byte
objects to establish the initial logical storage structure.

## 4. Infrastructure Provisioning Requirements

Terraform will provision and manage eight resources:

- Two S3 buckets
- Two backup prefix objects
- Two archive prefix objects
- Two validation prefix objects

Each bucket must be provisioned before its associated
prefix objects.

## 5. Future Production Requirements

The following requirements establish architectural
direction but are outside the current implementation
scope.

### 5.1 Active-Active Storage

Both buckets will actively receive storage objects.

Confirmation from both buckets is required before a
storage operation is considered fully successful.

Successful writes alone do not establish complete
system health. Outstanding discrepancies and data
integrity must also be evaluated.

### 5.2 Storage Health Classification

HEALTHY:
Both buckets are operational and required data
redundancy has been verified.

DEGRADED:
Only one bucket is operational, or required data
redundancy has not been fully established.

FAILED:
Neither bucket can fulfill its storage responsibilities.

### 5.3 Self-Healing Infrastructure

Where safely possible, the platform will:

1. Detect and report storage failures.
2. Maintain operations using healthy resources.
3. Attempt recovery of failed resources.
4. Provision replacement resources when necessary.
5. Synchronize required storage objects.
6. Verify integrity and completeness.
7. Restore healthy status following verification.

Temporary unavailability must be distinguished from
permanent failure before replacement infrastructure
is provisioned.

### 5.4 Degraded Operations

Degraded operations will be governed by both time
and quantity thresholds.

These thresholds will limit the duration of degraded
operations and the accumulation of data lacking
required redundancy.

AGC will establish and enforce these thresholds.

Specific threshold values remain undecided.

### 5.5 Role-Based Access Control

The platform will distinguish between operator,
administrator, and architectural authority.

Operators cannot modify or bypass established
failure-response policies.

Administrators may modify authorized configuration
within established policy boundaries.

Architectural authority may establish and modify
those boundaries.

Policy changes and authorized overrides must be
recorded and auditable.

### 5.6 Production Operational Restrictions

Loss of both S3 storage destinations must trigger
restrictions on normal production operations.

Loss of all required logging capabilities must halt
operations dependent upon reliable logging.

Recovery and diagnostic capabilities must remain
available through appropriate emergency mechanisms.

Specific operational restrictions and recovery
procedures remain subject to future architectural
decisions.

## 6. Terraform Failure-Recovery Considerations

Terraform does not guarantee transactional rollback
of infrastructure changes following a failed apply.

Provider versions, Terraform state, and actual
infrastructure represent distinct recovery concerns.

Restoring a previous configuration or state file does
not necessarily restore the previous infrastructure.

Before production adoption, AGC must establish and
validate procedures addressing:

- Provider upgrade failures
- Partial infrastructure provisioning
- State inconsistency and recovery
- Infrastructure reconciliation
- Restoration of known healthy infrastructure
- Verification following recovery

These concerns remain open architectural requirements.

## 7. Feasibility Acceptance Criteria

The current exercise will be considered successful
when all of the following have been verified:

1. Terraform configuration validation succeeds.
2. Terraform plan identifies exactly eight resources
   to create.
3. Terraform apply provisions all eight resources.
4. Independent AWS CLI verification confirms both
   buckets and all six zero-byte prefix objects.
5. Terraform state tracks all eight resources.
6. A subsequent Terraform plan reports no changes.
7. Terraform destroy removes all eight resources.
8. Independent AWS CLI verification confirms removal
   of both buckets.
9. Final Terraform state contains no managed resources.

## 8. Implementation Scope

The current exercise is limited to infrastructure
provisioning and resource lifecycle verification
using Terraform and Floci.

The following are excluded from current implementation:

- Production AWS deployment
- Application-level dual-write implementation
- Automated storage synchronization
- Automated infrastructure recovery and replacement
- RBAC implementation
- Operational restriction enforcement

Successful local provisioning does not establish
production readiness or validate active-active
operational behavior.

Production architecture and AWS service compatibility
must be independently validated before deployment.
