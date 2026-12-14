# Terraform Remote State Architecture

Architecture established: December 14, 2026.

## 1. Objective

Evaluate the feasibility of using Floci as a remote state backend
for Terraform-managed infrastructure.

This experiment extends the previously validated multi-resource
S3 provisioning and dependency management experiment established
at checkpoint `a9b14f6`.

The objective is to validate remote state storage, state locking,
state versioning, controlled execution, and independent backend
lifecycle management without introducing unnecessary changes
to the existing workload infrastructure.

Successful completion establishes feasibility within the tested
environment. It does not establish production readiness or
complete AWS compatibility.

## 2. Architectural Principles

The following architectural principles govern this experiment:

- Infrastructure state must have a single authoritative source.
- Concurrent operations against shared state must be controlled.
- Lock contention must be subject to bounded waiting.
- Infrastructure authorization applies to the exact changes
  contained in an approved execution plan.
- Management infrastructure must have a lifecycle independent
  of the infrastructure it manages.
- State protection must preserve historical versions for recovery.
- State recovery must include infrastructure reconciliation
  before normal infrastructure management resumes.
- Infrastructure behavior must be independently verified.
- Experimental findings must not exceed the scope of the
  evidence collected.

## 3. Infrastructure Ownership

### 3.1 Management Infrastructure

Management infrastructure consists of a dedicated S3 bucket
responsible for storing Terraform state and associated state
lock objects.

The backend bucket must:

- Exist before Terraform backend initialization.
- Be provisioned independently using AWS CLI.
- Have S3 object versioning enabled.
- Remain outside the workload Terraform configuration.
- Remain operational throughout workload provisioning,
  modification, and destruction.
- Be removed only through a separately authorized cleanup
  operation.

The bootstrap procedure must be documented and repeatable.

AWS CLI is selected for this feasibility experiment to avoid
introducing an additional Terraform configuration, state file,
and execution lifecycle.

This decision does not establish the eventual production
backend provisioning architecture.

### 3.2 Managed Infrastructure

The existing eight-resource Terraform configuration will be
reused without changing the established logging storage
architecture.

| Bucket | Object keys |
|---|---|
| `agc-logging-storage-001` | `archives/`, `backups/`, `validations/` |
| `agc-logging-storage-002` | `archives/`, `backups/`, `validations/` |

The workload consists of:

- Two S3 buckets.
- Six zero-byte S3 prefix marker objects.
- Eight total Terraform-managed resources.

The dedicated state backend bucket is not included in this
resource count.

Reusing the existing configuration isolates remote state
management as the primary experimental variable.

## 4. Remote State Management

Terraform state will be stored using Terraform's native S3
backend against Floci.

Remote state must provide a single authoritative record of
the infrastructure managed by the workload configuration.

The experiment must independently verify:

- Successful backend initialization.
- Creation of the remote state object.
- Successful retrieval of remote state.
- Consistency between recorded state and actual infrastructure.
- Persistence of state across Terraform invocations.
- An empty managed resource inventory following workload
  destruction.

State files must not be committed to version control.

## 5. Concurrency Protection

### 5.1 State Locking

Terraform's native S3 state locking mechanism will be evaluated
against Floci.

State locking must provide exclusive lock ownership for
operations requiring a state lock.

A competing operation must not proceed with infrastructure
changes while another operation holds the lock.

The experiment will evaluate native S3 lockfile behavior
rather than introduce a custom distributed locking mechanism.

### 5.2 Bounded Waiting

Operations encountering an existing state lock must wait
for a configurable, predetermined period.

If the lock cannot be acquired within that period, the
operation must terminate unsuccessfully and report the
contention condition.

An operation that fails to acquire the required lock must
not proceed with infrastructure changes.

Indefinite waiting is not an acceptable operational behavior.

### 5.3 Abandoned Lock Recovery

Automatic recovery from abandoned locks is a desirable future
operational capability.

However, elapsed time alone is insufficient to establish
that a lock has been abandoned.

Future recovery architecture may evaluate:

- Process liveness verification.
- Heartbeats and renewable leases.
- Loss of lock ownership detection.
- Prevention of stale lock holders issuing further changes.
- Controlled operation re-queuing.
- State and infrastructure reconciliation.

Previously submitted infrastructure requests may continue
executing after a process loses lock ownership.

These capabilities must not be assumed to exist within
Terraform's native S3 locking mechanism.

Custom automated abandoned-lock recovery is outside the
scope of this experiment.

## 6. Execution Planning and Authorization

The controlled execution planning standard established in
the preceding feasibility experiment remains mandatory.

Provisioning and destruction must use reviewed saved
execution plans.

Authorization applies to the exact infrastructure changes
contained in the approved plan.

If a saved plan becomes stale, it must not be reused as
though its previous authorization remains valid.

A replacement plan must be:

1. Generated against the current state and infrastructure.
2. Reviewed for its proposed infrastructure changes.
3. Explicitly authorized before execution.

Saved execution plans are not transactional rollback
mechanisms and do not guarantee successful execution.

Saved execution plans must not be committed to version control.

## 7. State Protection and Recovery

### 7.1 Object Versioning

S3 object versioning must be enabled on the dedicated
backend bucket.

Versioning preserves historical versions of the state object
and supports recovery from accidental overwriting or
corruption.

Versioning does not prevent an object from being overwritten.

The experiment must independently verify that historical
state object versions are retained and retrievable.

Successful acceptance of a bucket versioning API request
alone is insufficient evidence of functional versioning.

### 7.2 State Recovery

Restoring a previous state object version does not restore
the infrastructure itself to its previous condition.

Infrastructure changes may have occurred after the
historical state version was recorded.

Before normal infrastructure management resumes following
state recovery, the restored state must be reconciled
against the actual infrastructure.

Reconciliation may require:

- Independent infrastructure inspection.
- Identification of untracked resources.
- Importing existing infrastructure into Terraform state.
- Correcting recorded state information.
- Generating a replacement execution plan.
- Reviewing and authorizing the replacement plan.

Full state recovery and reconciliation exercises are
outside the scope of this experiment.

## 8. Controlled Testing Methodology

### 8.1 Baseline Comparison

The previously validated eight-resource configuration
provides the experimental baseline.

Remote backend behavior will be evaluated without changing
the established workload resource topology.

### 8.2 Independent Verification

AWS CLI will be used to independently verify infrastructure
and backend behavior against Floci.

Terraform's reported success alone is insufficient evidence
that the expected infrastructure exists or behaves correctly.

### 8.3 Controlled Fault Injection

Lock contention will be evaluated by deliberately introducing
a controlled lock condition.

A valid simulated lock object may be created independently
using AWS CLI in the dedicated experimental backend.

The simulated lock must:

- Correspond to the workload's configured state lock path.
- Contain appropriate lock metadata.
- Be introduced only when no legitimate Terraform operation
  holds the lock.
- Remain present throughout the contention test.
- Be removed through an explicitly controlled cleanup step.

A competing Terraform operation must demonstrate that it
cannot acquire the existing lock and that it terminates
after the configured lock timeout.

Normal Terraform lock acquisition and release must also
be evaluated independently of the simulated lock condition.

Simulated contention demonstrates Terraform's response to
an existing lock object. It does not independently establish
atomic lock acquisition or correct coordination between
multiple live Terraform processes.

Experimental findings must preserve this distinction.

## 9. Acceptance Criteria

| ID | Test | Expected result |
|---|---|---|
| AC-01 | Backend provisioning | Dedicated state bucket created independently using AWS CLI. |
| AC-02 | Bucket versioning | Versioning enabled and independently verified. |
| AC-03 | Backend initialization | Terraform initializes successfully against Floci's S3 endpoint. |
| AC-04 | Configuration validation | Existing workload configuration remains valid. |
| AC-05 | Execution planning | Eight additions, no changes or destructions. |
| AC-06 | Infrastructure provisioning | Eight resources created using the approved saved execution plan. |
| AC-07 | Independent verification | Two workload buckets and six zero-byte prefix marker objects exist. |
| AC-08 | Remote state verification | Remote state object exists and records all eight managed resources. |
| AC-09 | State versioning verification | Historical state object versions remain retrievable after a subsequent state update. |
| AC-10 | State lock acquisition | Native Terraform S3 lock acquisition is independently demonstrated. |
| AC-11 | Concurrent access protection | Terraform cannot acquire an existing simulated state lock. |
| AC-12 | Bounded waiting | Competing operation terminates unsuccessfully after its configured lock timeout. |
| AC-13 | State lock release | Terraform releases its lock following normal operation completion. |
| AC-14 | Idempotency | Subsequent planning reports no infrastructure changes. |
| AC-15 | Infrastructure destruction | Eight workload resources destroyed using an approved saved execution plan. |
| AC-16 | Backend independence | Dedicated state bucket survives workload infrastructure destruction. |
| AC-17 | Final state verification | Remote state contains no remaining managed resources. |
| AC-18 | Controlled cleanup | Backend independently removed, including retained object versions and delete markers, following explicit authorization. |

All acceptance criteria must be evaluated and their results
documented.

Unsupported behavior, failed tests, and inconclusive results
must be explicitly recorded rather than treated as successful
validation.

## 10. Scope Limitations

The following capabilities are outside the scope of this
feasibility experiment:

- Custom distributed locking mechanisms.
- Heartbeat-based lock ownership verification.
- Automated abandoned-lock recovery.
- Automated operation re-queuing.
- Full state recovery and infrastructure reconciliation.
- Production access control and security hardening.
- Production backend availability and disaster recovery.
- Automated CI/CD integration.
- Comprehensive live concurrent execution testing.

These limitations do not invalidate the experiment.

They establish the boundaries within which experimental
results may be interpreted.

## 11. Engineering Workflow

### Stage One: Architecture

- Establish architectural requirements.
- Define experimental scope.
- Establish acceptance criteria.
- Document architectural decisions.
- Review and commit the architecture.

### Stage Two: Implementation and Verification

- Implement the approved architecture.
- Review configuration and execution plans.
- Execute controlled feasibility tests.
- Independently verify infrastructure behavior.
- Record results and limitations.
- Perform authorized infrastructure cleanup.
- Review and commit the completed experiment.

Implementation must not begin until the Stage One
architectural checkpoint has been committed.

## 12. Related Documentation

- [Logging Storage Architecture](logging-storage-architecture.md)
- [Feasibility Experiment Results](../README.md)

Baseline checkpoint: `a9b14f6`
