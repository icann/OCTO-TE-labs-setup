# Architecture & Engineering Handbook Changelog

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

This changelog records significant updates to the OCTO-TE Labs Architecture & Engineering Handbook. It records documentation evolution rather than serving as the implementation release log.

Routine wording, spelling, or formatting changes do not normally require an entry.

---

# Version History

## 2026-12-18 - DOC-CONV-1 v2 Branch Consolidation Plan

This unapplied preparation supersedes v1's incorrect clean-identity prerequisite.
The separately captured Foundation 1B candidate has three modified sources and
one untracked installer. Preserve all four outside the documentation commit,
record their unaccepted status and the reproduced isolated AWK parser failure,
and keep the agreed hardening-first integration order. No runtime fix is included.

**Status:** In Review; maintainer-confirmed direction, not merge/runtime approval.

Prepared one canonical R0-R6 roadmap path, with identical proposed bytes for the
two specialist branches. Linked current planning and task ownership, protected the
earlier `nico` promotion's review scope and kept TASK-0071 open before code pushes.
Recorded the completed pinned tree comparison and prior documentation publication
without claiming secret, merge, S3 or runtime acceptance. Corrected the identity
manifest TODO and required branch-qualified S-0008 history before integration.
No source, test, workflow, ADR or historical entry is rewritten by this batch.

This entry describes the prepared content. Its application and publication must
be confirmed by the operator's results; no push is inferred from this file.

---

## 2026-12-17 - DOC-DS-3 Project Capture and Publication Boundary

**Status:** In Review; documentation-only, no release or runtime activation.

Recorded the operator's successful DOC-DS-2 application (34 pending paths) and
reviewed the full sanitized project capture. Added the root README's missing DS
candidate warning, documented unrestricted push-to-S3 behavior and a docs-only
publication boundary, and clarified the incomplete `start_all` web-service path.
The existing critical WebSSH, bootstrap-credential, routing, DS and durability
findings remain open. Added S-0010 and publication/comparison tasks without
rewriting the five original DS reviews or S-0001 through S-0009.

Public hardening ref and local HEAD match in the supplied `ls-remote` capture;
complete current `main`/`nico`/`nico-auth` tree comparison was not obtained.
No statement of complete cross-branch parity, secret-free history or live safety
is made. DOC-DS-3 prepares ten Markdown replacements and one addition, producing
38 pending paths. Its application and any later documentation-only commit/push
must be evidenced separately. No source/workflow change or DS rerun is included.

---

## 2026-12-17 - DOC-DS-2 Pre-DS Continuity Reconciliation

**Status:** In Review; documentation-only candidate, not a release.

Recorded the operator's successful DOC-DS-1 local application and completed
TASK-0060 within its documentary scope. Added a PHP/P1 checkpoint distinguishing
committed hardening, direct runtime evidence, handoff-only publication/identity
statements and the uninstalled DS candidate. Reconciled the living P0-P3 plan
and software reference: P1 source/startup is implemented, old source files are
not consumed by shared `hostX`, and live DS acceptance plus P2/P3 remain open.

Added S-0009, KB-0030/0031 and separate follow-up tracking TASK-0068 through
TASK-0070. No ADR is allocated or imported. Original DS reviews, earlier log
entries, tested code and runtime configuration remain unchanged. No package
availability/security assessment, remote publication check or DS suite was run.

Scope: thirteen existing Markdown replacements and one new checkpoint; exact
thirty-path DOC-DS-1 input to expected thirty-four pending paths. Application of
DOC-DS-2 is not claimed until the operator supplies its result. Document review,
stable promotion and runtime acceptance remain separate.

---

## 2026-12-17 - DOC-DS-1: DS Candidate Evidence Through DS-1B.4

### Audited source and scope

- Reconciled against the operator's full 49-Markdown export and repository-state
  capture at `2026-12-17T22:01:09Z`, not reconstructed file names or an old master.
- Updated eleven existing Markdown files and added the
  [DS hardening checkpoint](development/ds-hardening-checkpoint-ds1b4.md).
- Preserved all eighteen previous candidate paths, including the five DS reviews.
  Expected local pending scope after application: thirty paths; no commit or
  publication is implied by this changelog entry.

### Recorded evidence and boundaries

- Added Engineering Log S-0008 and Knowledge Base KB-0025 through KB-0029.
- Tracked the open remediation as BUG-0048 and TASK-0060 through TASK-0067,
  distinguishing completed offline evidence from unaccepted live operation.
- Indexed existing DS reviews and the existing platform policy/plan without
  creating a new ADR or changing reserved identity-workstream identifiers.
- Clarified legacy cron/TSIG/BIND descriptions and candidate versus live DS state
  in DNS capabilities, platform services and the implementation snapshot.
- Recorded DS-1B.4's split-platform result: 38 Python/filesystem methods and
  16 subcases on Mac; two PHP 8.3 generated-context methods on EC2 with distinct
  producer/worker identities. No aggregate coverage or deployment-time claim.

### Still open

Durable enqueue/admission, real nginx/PHP-FPM, installed lifecycle/promotion,
executor containment/reconciliation, per-deployment TSIG and all-writer migration,
CDS ordering, crash/reversible DNS acceptance and comparable cost measurement.
This is documentation only, In Review, with no deployment or release approval.

---

## 2026-09-01 - Integrated Instructions and Deployment UX

### Added operational instruction control

- Added the cross-profile `IntegratedInstructions=YES/NO` deployment option.
- `YES` preserves the integrated per-group instruction workflow and requires a non-empty `labInstructions` source URL.
- `NO` omits the group-page link, skips the Jekyll instruction build, and removes the reserved per-group `instructions` path.
- Validated both modes with three-group Lab Type 1 deployments and clean `cloud-init` completion.

### Improved CloudFormation operator experience

- Grouped all template parameters by operator task with `AWS::CloudFormation::Interface`.
- Added friendly console labels while preserving the existing CLI/API parameter IDs.
- Verified a Quick Create path with editable `LAB-YYYYMMDD-LOCATION` stack-name prefill and an explicit active-region warning.
- Clarified the `DnsName` policy and its complete 3-32 character validation message.

### Recorded lifecycle evidence and follow-up

- Revalidated deletion and immediate recreation of `testing.te-labs.training`, including A, AAAA, delegation, DS publication, HTTPS, and DNSSEC validation.
- Recorded that recursive and workstation resolver state can lag briefly after the authoritative and Route 53 state is already correct.
- Identified that `--deploy` currently performs `wipe` before the enabled-instruction source validation inside `deploy()`.
- Reserved `/var/www/<DOMAIN>/html/grpN/instructions` for the integrated pipeline because `NO` removes that path unconditionally.
- Recorded the publication-workflow region mismatch: the sync action declares `us-east-2`, while the current `nico` bucket is in `us-east-1`.

### Implementation and documentation commits

- `0a8832c` - Add optional integrated lab instructions.
- `6793da4` - Group CloudFormation deployment parameters.
- `51e3d71` - Clarify DNS name validation guidance.
- `dc719a4` - Include DNS name length in validation message.
- `9e37720` - Document integrated instructions and deployment UX.

---

## 2026-08-31 - Verified Implementation Reconciliation, Batch 4

### Completed architecture and navigation coverage

- Refreshed the Architecture Map and Platform Overview.
- Replaced the Routing Capabilities placeholder with a current-state and recovery reference.
- Updated Engineering Principles to include security, lifecycle, reproducibility, ownership, and measured scalability.
- Reviewed ADR-0001 against the reconciled engineering model.
- Replaced section README placeholders with navigable indexes.
- Added a complete acronym and abbreviation reference.

### Developed future-design proposals

- Defined a candidate capability model and capability lifecycle.
- Defined target module contracts and incremental modularization principles.
- Defined a capability-driven future orchestrator with profile compatibility.
- Defined the target direction and validation gates for routing and RPKI recovery.

### Final consistency work

- Reconciled documentation status tables and reading paths.
- Marked future-design documents as Draft and current-state documents as In Review.
- Established deployment and security hardening as the next engineering phase.

---

## 2026-08-31 - Verified Implementation Reconciliation, Batch 3

### Updated institutional memory

- Expanded the Knowledge Base with durable architecture, lifecycle, scaling, security, and operational findings.
- Updated the Engineering Log with the August 2026 validation and documentation phases.
- Rebuilt the Engineering Backlog around confirmed bugs, debt, improvements, and future work.
- Updated the Roadmap, immediate To-do, and Ideas documents.

### Added decision record

- Added ADR-0002, Shared DNS Service Separation, with status In Review.
- Updated the ADR index and cross references.

---

## 2026-08-31 - Verified Implementation Reconciliation, Batch 2

### Documented networks and platform services

- Current network topology, backbone, group networks, IPv4, IPv6, NAT64, and prepared routes.
- DNS capabilities and shared DNS-service behavior.
- nginx, WebSSH, authentication, certificate, instructions, and supporting host services.
- AWS resources and services.
- LXD profiles, templates, limits, storage, and instance inventory.
- Container naming, addressing, ports, protocols, and software stack.
- Mermaid deployment-flow and network-topology diagrams.

### Registered hardening findings

- WebSSH virtual host without nginx-layer authentication.
- Fixed bootstrap credentials inherited from base templates.
- WireGuard parameter, DNAT, cleanup, and Security Group mismatch.
- Per-group validator template-name mismatch.
- External dependency and runtime installation risks.

---

## 2026-08-31 - Verified Implementation Reconciliation, Batch 1

### Replaced placeholders with verified documentation

- Deployment lifecycle from S3 and CloudFormation through `cloud-init`, host preparation, container templates, orchestration, publication, and participant access.
- Shell orchestration model implemented by `scripts/setup-lab.sh` and `scripts/lab-tools/`.
- Current implementation map covering AWS, the EC2 host, LXD, shared DNS services, per-group resources, web access, and DNSSEC lifecycle.
- Current Lab Type 1-4 reference, including verified DNS profiles and known routing-profile limitations.
- DNS naming and parent-zone ownership reference.

### Updated operational guidance

- Clarified that CloudFormation `CREATE_COMPLETE` does not imply completion of the internal deployment.
- Corrected SSH access to use the CloudFormation-managed `ec2-<DnsName>.<DnsParent>` name on TCP/8484.
- Added the validated `cloud-init` completion criteria.
- Removed manual Route 53 record deletion from the normal stack take-down procedure.
- Documented the custom DS cleanup resource and idempotent deletion behavior.
- Documented support for lowercase DNS labels containing hyphens.
- Documented `AmiOverride` for exceptional updates of existing stacks.
- Documented the destructive internal `--deploy` workflow.

### Recorded current DNS architecture

- `dnsdist` public frontend at `100.64.0.53`.
- `ns1` platform authority at `100.64.0.54`.
- `auth-exercise` exercise authority at `100.64.0.55-100.64.0.57`.
- `auth-rpz` RPZ authority at `100.64.0.58`.
- Conditional group-authoritative pools in `dnsdist`: disabled for Lab Type 1 and retained as IPv4/IPv6 backends for Lab Type 2.

### Recorded known limitations

- Current 3-64 group limit in the shell orchestrator.
- Lab Type 3 `StudentAuthServers`/`StudentAuth` mismatch.
- Unconditional `grpN` delegations in the platform zone when group authority is disabled.
- Per-group RPKI template-name mismatch between `RPKIfortX` and `fortX`.
- Missing CloudFormation security-group ingress for the routing-profile WireGuard UDP port.
- The historical `-d` short option is accepted by `getopt` but not handled by the command parser.
- Routing and RPKI profiles require renewed validation.
- NAT64 wipe behavior and external dependency hardening remain pending.
- Higher scalability recovery and documentation are pending.

### Implementation baseline referenced

The reconciliation reflects the `nico` branch through implementation commit `b9ce623` and the August 2026 validation sessions.

---

## 2026-07-31 - Sprint 0, Architecture Foundation

### Added

- Initial Architecture & Engineering Handbook.
- Engineering Principles.
- Architecture Map.
- Platform Overview.
- Knowledge Base.
- ADR-0001.
- Engineering Log.
- Engineering Backlog.
- Documentation structure.
- Engineering workflow.
- Architecture review process.

### Established

- Capability-driven architecture.
- Architecture-driven engineering.
- Knowledge Base methodology.
- Engineering identifiers.
- Architecture Candidates.

---

# Review Status

**Current Status:** In Review

**Next Review:** After the first hardening implementation batch is documented.
