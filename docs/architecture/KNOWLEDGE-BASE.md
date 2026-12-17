# Knowledge Base

**Status:** In Review

**Last Updated:** 2026-12-17

---

# Purpose

The Knowledge Base is the long-term engineering memory of OCTO-TE Labs.

Architecture documents explain the current structure, reference documents record exact values, ADRs preserve significant decisions, and development documents track work. The Knowledge Base preserves lessons that should remain useful after an individual debugging session, deployment, or sprint has ended.

It records:

- durable architecture knowledge;
- implementation behavior worth preserving;
- historical context;
- operational lessons;
- measured engineering observations;
- architecture candidates that have not yet become decisions.

---

# Scope Boundaries

The Knowledge Base does not replace:

- [`02-deployment-flow.md`](02-deployment-flow.md);
- [`03-orchestrator.md`](03-orchestrator.md);
- [`08-implementation.md`](08-implementation.md);
- Architecture Decision Records under [`../decisions/`](../decisions/README.md);
- the [`Engineering Log`](../development/engineering-log.md);
- the [`Engineering Backlog`](../development/engineering-backlog.md).

A Knowledge Base entry should explain a durable lesson, not duplicate a complete implementation description.

---

# Knowledge Categories

| Category | Purpose |
|---|---|
| Architecture Knowledge | Stable relationships and boundaries in the platform |
| Implementation Knowledge | Verified behavior of the current implementation |
| Historical Knowledge | Context from earlier versions or migrations |
| Engineering Observation | Evidence-based operational or performance findings |

---

# Architecture Candidates

Architecture Candidates are promising ideas that have not been approved through an ADR.

## AC-0001 - Capability-Based Lab Composition

**Status:** Candidate

Future versions could compose labs from selected capabilities instead of relying only on numeric Lab Types.

Candidate capabilities include:

- Recursive DNS;
- Authoritative DNS;
- DNSSEC;
- Universal Acceptance;
- DNS Monitoring;
- BGP;
- Anycast;
- RPKI.

**Planned Review:** EPIC-003

**Related:** AC-0002, AC-0003, [`../design/future-capabilities.md`](../design/future-capabilities.md)

---

## AC-0002 - Capability Taxonomy

**Status:** Candidate

Capabilities could be classified into a stable taxonomy that separates training-domain capabilities from deployment, security, and operational capabilities.

**Planned Review:** EPIC-003

**Related:** AC-0001, [`00-architecture-map.md`](00-architecture-map.md)

---

## AC-0003 - Training Profiles

**Status:** Candidate

Instructor-facing Training Profiles could select a coherent capability set such as Recursive DNS Fundamentals, Authoritative DNS Operations, Secure Routing Fundamentals, Anycast Deployment, or Advanced DNSSEC.

**Planned Review:** EPIC-003

**Related:** AC-0001, AC-0002, [`../design/future-orchestrator.md`](../design/future-orchestrator.md)

---

## AC-0004 - ADR Classification

**Status:** Candidate

If the number of ADRs grows substantially, ADRs could be grouped into foundational, platform, deployment, and capability decisions. The additional classification should not be introduced before it provides clear navigation value.

**Planned Review:** EPIC-003

**Related:** [`../decisions/README.md`](../decisions/README.md)

---

# Engineering Knowledge Index

| Entry | Title | Category | Date |
|---|---|---|---|
| KB-0001 | Capability-Driven Architecture | Architecture Knowledge | 2026-07-31 |
| KB-0002 | Architecture and Implementation Separation | Architecture Knowledge | 2026-07-31 |
| KB-0003 | Lifecycle-Oriented Analysis | Engineering Observation | 2026-07-31 |
| KB-0004 | Handbook as an Engineering Asset | Architecture Knowledge | 2026-07-31 |
| KB-0005 | CloudFormation Completion Is Not Lab Readiness | Implementation Knowledge | 2026-08-30 |
| KB-0006 | Shared DNS Roles Must Remain Separated | Architecture Knowledge | 2026-08-23 |
| KB-0007 | DNS Record Ownership Defines Cleanup Responsibility | Implementation Knowledge | 2026-08-30 |
| KB-0008 | Resource Generation Must Follow Enabled Capabilities | Engineering Observation | 2026-08-31 |
| KB-0009 | LXD Memory Limits Are Ceilings, Not Reservations | Implementation Knowledge | 2026-08-23 |
| KB-0010 | The LXD API Is the Authoritative Instance Inventory | Engineering Observation | 2026-08-23 |
| KB-0011 | Prepared Underlay and On-Demand Group Resources Form a Hybrid Scale Model | Architecture Knowledge | 2026-08-23 |
| KB-0012 | The Original Platform Demonstrated More Than 100 Groups | Historical Knowledge | 2026-08-23 |
| KB-0013 | External Repositories Can Break an Unchanged Deployment | Engineering Observation | 2026-08-31 |
| KB-0014 | A Moving AMI Alias Can Replace an Existing EC2 Instance | Implementation Knowledge | 2026-08-30 |
| KB-0015 | Hyphenated Lab DNS Labels Are Supported End to End | Implementation Knowledge | 2026-08-31 |
| KB-0016 | Provisioned Containers and Exercise-Ready Services Are Different States | Implementation Knowledge | 2026-08-23 |
| KB-0017 | Apex DS and Group DS Records Use Different Control Paths | Implementation Knowledge | 2026-08-31 |
| KB-0018 | Fixed Bootstrap Credentials and an Unprotected WebSSH Frontend Are Priority Risks | Engineering Observation | 2026-08-31 |
| KB-0019 | dnsdist Backend Count Has a Material Resource Cost | Engineering Observation | 2026-08-31 |
| KB-0020 | Integrated Instructions Separates Capability from Source Configuration | Architecture Knowledge | 2026-09-01 |
| KB-0021 | Destructive Redeploys Require Preflight Validation Before Wipe | Engineering Observation | 2026-09-01 |
| KB-0022 | CloudFormation Console UX Does Not Change Deployment Semantics | Implementation Knowledge | 2026-09-01 |
| KB-0023 | Immediate DNS Name Reuse Is Compatible but Resolver Cache State Is External | Engineering Observation | 2026-09-01 |
| KB-0024 | Generated Instruction Paths Need Explicit Ownership | Architecture Knowledge | 2026-09-01 |
| KB-0025 | Candidate, Offline Acceptance and Live Operation Are Different States | Engineering Observation | 2026-12-17 |
| KB-0026 | Writer Authority Must Come from a Trusted Channel | Architecture Knowledge | 2026-12-17 |
| KB-0027 | Uncertain Effects Require Reconciliation, Not Blind Retry | Implementation Knowledge | 2026-12-17 |
| KB-0028 | Detached Provisioning Is Not Publication Durability | Implementation Knowledge | 2026-12-17 |
| KB-0029 | Documentation Batches Must Preserve the Tested Candidate | Engineering Observation | 2026-12-17 |
| KB-0030 | Dependency Exceptions Belong to Their Consumers | Implementation Knowledge | 2026-12-17 |
| KB-0031 | Acceptance Does Not Transfer Across Changed Execution Paths | Engineering Observation | 2026-12-17 |

---

# Engineering Knowledge

## KB-0001 - Capability-Driven Architecture

**Date:** 2026-07-31

**Category:** Architecture Knowledge

**Summary:** OCTO-TE Labs is organized conceptually around training domains and capabilities rather than around individual software products.

**Related:** [`../decisions/ADR-0001-architecture-driven-engineering.md`](../decisions/ADR-0001-architecture-driven-engineering.md), AC-0001

---

## KB-0002 - Architecture and Implementation Separation

**Date:** 2026-07-31

**Category:** Architecture Knowledge

**Summary:** Architecture describes intended structure. Implementation documents describe the current branch. Future-design documents describe proposed evolution. Keeping these layers separate prevents current shell details from becoming permanent architectural constraints.

**Related:** [`ENGINEERING-PRINCIPLES.md`](ENGINEERING-PRINCIPLES.md), [`08-implementation.md`](08-implementation.md)

---

## KB-0003 - Lifecycle-Oriented Analysis

**Date:** 2026-07-31

**Category:** Engineering Observation

**Summary:** The most reliable way to understand the platform is to trace its complete lifecycle from repository publication through CloudFormation, cloud-init, LXD orchestration, participant activation, internal redeployment, and stack deletion.

**Related:** [`02-deployment-flow.md`](02-deployment-flow.md)

---

## KB-0004 - Handbook as an Engineering Asset

**Date:** 2026-07-31

**Category:** Architecture Knowledge

**Summary:** The Handbook is part of the platform and must evolve with verified implementation behavior. Documentation debt is engineering debt.

**Related:** [`../README.md`](../README.md), [`ENGINEERING-PRINCIPLES.md`](ENGINEERING-PRINCIPLES.md)

---

## KB-0005 - CloudFormation Completion Is Not Lab Readiness

**Date:** 2026-08-30

**Category:** Implementation Knowledge

**Summary:** `CREATE_COMPLETE` confirms AWS resource creation, but the EC2 UserData deployment can still be running or can later fail. Operational readiness requires `cloud-init status --long` to report `done` with no errors and the orchestration log to reach `DEPLOY DONE`.

**Operational Consequence:** Operators must not use CloudFormation status alone as the lab readiness signal.

**Related:** [`02-deployment-flow.md`](02-deployment-flow.md), IMP-0043

---

## KB-0006 - Shared DNS Roles Must Remain Separated

**Date:** 2026-08-23

**Category:** Architecture Knowledge

**Summary:** The verified DNS architecture separates the public frontend, platform authority, exercise authority, and RPZ authority:

```text
dnsdist       100.64.0.53
ns1           100.64.0.54
auth-exercise 100.64.0.55-.57
auth-rpz      100.64.0.58
```

Each role has a different lifecycle and responsibility. Combining them would increase coupling and make exercises, policy service, and public dispatch harder to reason about.

**Related:** [`../decisions/ADR-0002-shared-dns-service-separation.md`](../decisions/ADR-0002-shared-dns-service-separation.md), [`05-dns-capabilities.md`](05-dns-capabilities.md)

---

## KB-0007 - DNS Record Ownership Defines Cleanup Responsibility

**Date:** 2026-08-30

**Category:** Implementation Knowledge

**Summary:** CloudFormation automatically removes records declared as `AWS::Route53::RecordSet`. The lab apex DS is created later by EC2-side automation and therefore requires an independent CloudFormation custom resource for deletion.

**Operational Consequence:** Cleanup must be external to the EC2 so it still works after a failed internal deployment or during EC2 removal.

**Validation:** Create, delete, and immediate recreate with the same DNS name succeeded. Cleanup was also verified from both CLI and console deletion paths.

**Related:** [`02-deployment-flow.md`](02-deployment-flow.md), commit `f37fc40`

---

## KB-0008 - Resource Generation Must Follow Enabled Capabilities

**Date:** 2026-08-31

**Category:** Engineering Observation

**Summary:** Lab Type 1 does not create group authoritative containers. Generating four `dnsdist` backend objects per group anyway created hundreds of nonexistent downstreams. Conditioning those objects on `StudentAuth=YES` removed the unnecessary resource cost.

**Operational Consequence:** Future orchestration should derive service objects from enabled capabilities rather than only from the group count.

**Related:** AC-0001, [`03-orchestrator.md`](03-orchestrator.md), IMP-0050

---

## KB-0009 - LXD Memory Limits Are Ceilings, Not Reservations

**Date:** 2026-08-23

**Category:** Implementation Knowledge

**Summary:** `limits.memory: 2GB` protects the host from one container consuming all memory. It does not reserve 2 GB for every instance. Actual capacity must be evaluated from measured usage, shared kernel behavior, workload, and role-specific limits.

**Operational Consequence:** Global RPKI validators and `dnsdist` can require higher role-specific ceilings without implying equivalent reservation.

**Related:** [`../reference/lxd.md`](../reference/lxd.md), IMP-0055

---

## KB-0010 - The LXD API Is the Authoritative Instance Inventory

**Date:** 2026-08-23

**Category:** Engineering Observation

**Summary:** Parsing the default CSV output of `lxc list` produced false counts because multiple address rows were mistaken for instances. The API endpoint `/1.0/instances` provides one canonical entry per instance.

**Recommended Method:**

```bash
lxc query /1.0/instances | jq 'length'
lxc query '/1.0/instances?recursion=1' | jq -r 'group_by(.status)[] | "\(.[0].status): \(length)"'
```

**Related:** TASK-0050, [`../reference/lxd.md`](../reference/lxd.md)

---

## KB-0011 - Prepared Underlay and On-Demand Group Resources Form a Hybrid Scale Model

**Date:** 2026-08-23

**Category:** Architecture Knowledge

**Summary:** The host prepares routes for a larger design capacity, while LXD bridges and containers are created only for selected groups. This preserves fast expansion without paying the runtime memory cost of pre-creating every container.

**Operational Consequence:** Route capacity, supported group limit, deployed group count, and actual container count are separate concepts and must not be represented by one variable.

**Related:** [`04-network-topology.md`](04-network-topology.md), EPIC-005

---

## KB-0012 - The Original Platform Demonstrated More Than 100 Groups

**Date:** 2026-08-23

**Category:** Historical Knowledge

**Summary:** The original implementation was tested with more than 100 complete groups, representing more than 700 containers, on a host with 128 GiB of RAM. It prepared host networking and high-scale kernel/LXC parameters, then created group bridges and containers during deployment.

**Operational Consequence:** Recovering 100+ group capacity is a demonstrated historical objective, not an arbitrary new target. The current implementation must still be re-benchmarked before claiming equivalent support.

**Related:** EPIC-005, [`../development/roadmap.md`](../development/roadmap.md)

---

## KB-0013 - External Repositories Can Break an Unchanged Deployment

**Date:** 2026-08-31

**Category:** Engineering Observation

**Summary:** An FRRouting repository index temporarily advertised `10.7.1` packages whose referenced files returned HTTP 404. A new deployment failed while the project code was unchanged; a later identical deployment succeeded after the upstream repository became consistent.

**Operational Consequence:** Runtime dependency resolution reduces reproducibility. Pinning, caching, prebaked images, retries, and explicit release manifests should be evaluated during hardening.

**Related:** TD-0041, IDEA-0002

---

## KB-0014 - A Moving AMI Alias Can Replace an Existing EC2 Instance

**Date:** 2026-08-30

**Category:** Implementation Knowledge

**Summary:** `LatestUbuntu` resolves a moving SSM parameter. When the target AMI changes, an unrelated stack update can mark the EC2 instance for replacement because `ImageId` changed.

**Mitigation:** The optional `AmiOverride` parameter can pin an existing stack to its current AMI during an exceptional update. The change set must still be reviewed for other replacement causes.

**Validation Boundary:** Template validation passed. A live disposable-stack update test remains pending.

**Related:** IMP-0042, [`../reference/aws-resources.md`](../reference/aws-resources.md)

---

## KB-0015 - Hyphenated Lab DNS Labels Are Supported End to End

**Date:** 2026-08-31

**Category:** Implementation Knowledge

**Summary:** A lab created with `DnsName=dns-test` completed CloudFormation and cloud-init, loaded the BIND zone, published A/AAAA/NS/DS records, obtained HTTPS certificates, served WebSSH, validated DNSSEC through 1.1.1.1 and 8.8.8.8, and deleted cleanly.

**Operational Consequence:** Hyphens are supported when the label starts and ends with an alphanumeric character. The CloudFormation parameter now enforces that rule.

**Related:** [`../reference/dns-naming.md`](../reference/dns-naming.md)

---

## KB-0016 - Provisioned Containers and Exercise-Ready Services Are Different States

**Date:** 2026-08-23

**Category:** Implementation Knowledge

**Summary:** The platform deployment creates participant DNS containers and topology. The instructor later runs `do-dns-lab.sh` to install and configure BIND, Unbound, and NSD for the exercise.

**Operational Consequence:** A successful Lab Type 1 or Type 2 platform deployment is not proof that every participant DNS daemon is already listening on port 53.

**Related:** [`../reference/lab-types.md`](../reference/lab-types.md)

---

## KB-0017 - Apex DS and Group DS Records Use Different Control Paths

**Date:** 2026-08-31

**Category:** Implementation Knowledge

**Summary:** The DS for the lab apex is written to the parent Route 53 zone. Group DS records are maintained inside the lab's own authoritative zone by `cdsupdate.pl` using authenticated `nsupdate` against `ns1`.

**Operational Consequence:** Route 53 cleanup applies to the lab apex DS, not to group DS records stored inside the deleted lab zone.

**Later checkpoint (2026-12-17):** The legacy manual/CDS writer paths have not
been migrated by DS-1A through DS-1B.4. The branch-local JSON candidate and its
runtime gates are recorded in the [DS checkpoint](../development/ds-hardening-checkpoint-ds1b4.md).
The distinction between LAB apex DS and group DS is unchanged.

**Related:** [`../reference/aws-services.md`](../reference/aws-services.md), [`05-dns-capabilities.md`](05-dns-capabilities.md)

---

## KB-0018 - Fixed Bootstrap Credentials and an Unprotected WebSSH Frontend Are Priority Risks

**Date:** 2026-08-31

**Category:** Engineering Observation

**Summary:** `hostX` is built with `sysadm:icannws`; `rtrX` also creates `rtradm:icannws`. Rotation is not uniform for every copied role. The active `webssh.<DOMAIN>` nginx virtual host also lacks `auth_basic` even though an htpasswd file is generated.

**Operational Consequence:** These are high-priority hardening items and must be fixed before broader production exposure or routing/RPKI recovery.

**Related:** BUG-0040, BUG-0041, [`07-platform-services.md`](07-platform-services.md)

---

## KB-0019 - dnsdist Backend Count Has a Material Resource Cost

**Date:** 2026-08-31

**Category:** Engineering Observation

**Summary:** In the 60-group resolver deployment, the incorrect 241-backend configuration reached about 6.1 GiB RSS and 263 threads. After the profile-aware fix, a 3-group Lab Type 1 deployment used one backend, 23 threads, and about 38 MiB RSS. The same host redeployed as Lab Type 2 used 13 backends, 35 threads, and about 350 MiB RSS.

**Caution:** These measurements demonstrate a strong relationship but do not define a linear per-backend cost or a maximum supported scale.

**Related:** IMP-0050, TASK-0051

---

## KB-0020 - Integrated Instructions Separates Capability from Source Configuration

**Date:** 2026-09-01

**Category:** Architecture Knowledge

**Summary:** `IntegratedInstructions` controls whether the platform-managed instruction capability is enabled, while `labInstructions` supplies the archive URL only when that capability is enabled. The option is independent of numeric Lab Type and defaults to `YES` for compatibility with older generated or manually maintained configuration files.

**Operational Consequence:** A feature switch and its source configuration should remain separate. Disabling the feature must skip the full build/publication pipeline rather than merely hiding one link.

**Related:** FEAT-0040, [`02-deployment-flow.md`](02-deployment-flow.md), [`07-platform-services.md`](07-platform-services.md)

---

## KB-0021 - Destructive Redeploys Require Preflight Validation Before Wipe

**Date:** 2026-09-01

**Category:** Engineering Observation

**Summary:** The empty instruction-source check is at the beginning of `deploy()`, but the `--deploy` action invokes `wipe` before entering `deploy()`. An invalid enabled-instruction configuration can therefore destroy an existing internal environment before the error is reported.

**Operational Consequence:** All configuration checks capable of rejecting a deployment must run before destructive cleanup begins. Function-local validation is insufficient when the lifecycle action performs work before calling that function.

**Related:** BUG-0047, [`03-orchestrator.md`](03-orchestrator.md)

---

## KB-0022 - CloudFormation Console UX Does Not Change Deployment Semantics

**Date:** 2026-09-01

**Category:** Implementation Knowledge

**Summary:** `AWS::CloudFormation::Interface` groups and labels parameters only in the console; logical parameter IDs used by CLI and API remain unchanged. A Quick Create URL can pre-fill an editable stack name, but the active CloudFormation console region still determines where the stack resources are created. The S3 template artifact region is independent.

**Operational Consequence:** Operator-facing presentation can improve without changing automation contracts. Documentation and links must explicitly separate template location, active stack region, and editable pre-filled values.

**Related:** IMP-0044, TD-0047, [`../reference/aws-resources.md`](../reference/aws-resources.md), [`../reference/aws-services.md`](../reference/aws-services.md)

---

## KB-0023 - Immediate DNS Name Reuse Is Compatible but Resolver Cache State Is External

**Date:** 2026-09-01

**Category:** Engineering Observation

**Summary:** `testing.te-labs.training` was deleted and recreated immediately with new infrastructure. Route 53 delegation and DS publication, authoritative A/AAAA data, HTTPS, and DNSSEC validation all recovered correctly. A workstation resolver briefly returned AAAA but no A before converging, while the new authority, 1.1.1.1, and 8.8.8.8 already returned both records.

**Operational Consequence:** Infrastructure cleanup and immediate name reuse can be correct while a recursive or local resolver still presents transient incomplete, stale, or negative state. The test established resolver convergence, but did not isolate the resolver's internal caching mechanism; transient resolver state must be distinguished from platform failure.

**Related:** TASK-0040, [`../reference/dns-naming.md`](../reference/dns-naming.md)

---

## KB-0024 - Generated Instruction Paths Need Explicit Ownership

**Date:** 2026-09-01

**Category:** Architecture Knowledge

**Summary:** When `IntegratedInstructions=NO`, the current implementation removes `/var/www/<DOMAIN>/html/grpN/instructions` unconditionally. It does not detect whether content in that path came from the integrated pipeline or was placed there manually.

**Operational Consequence:** That path is currently reserved for platform-managed instructions. Alternative material that must survive redeployment must use another path or an external link until explicit ownership or preservation semantics are implemented.

**Related:** IMP-0046, [`07-platform-services.md`](07-platform-services.md)

---

## KB-0025 - Candidate, Offline Acceptance and Live Operation Are Different States

**Date:** 2026-12-17 (record date)

**Category:** Engineering Observation

**Summary:** The DS-1A through DS-1B.4 candidate passed named CLI/filesystem and detached-layout conditions while the new live DS path remained uninstalled. DS-1B.4 validation was split between 38 Python/filesystem methods on the Mac and two generated-context PHP methods on EC2.

**Operational Consequence:** Record the version, identity, environment and omitted tests for each result. Do not describe the split as forty methods run on each host, or convert a simulated executor result into DNS acceptance.

**Related:** TASK-0061, TASK-0067, [DS checkpoint](../development/ds-hardening-checkpoint-ds1b4.md)

---

## KB-0026 - Writer Authority Must Come from a Trusted Channel

**Date:** 2026-12-17 (record date)

**Category:** Architecture Knowledge

**Summary:** The DS candidate binds the rendered group/domain and the independent worker registry/channel to the permitted apex. Submitted JSON, owners, headers and filenames cannot independently authorize another group. A shared PHP UID remains trusted across all its accessible channels.

**Operational Consequence:** Preserve independent validation at the writer. UID ownership and per-group directories do not by themselves prove isolation from a compromised shared PHP process; actual nginx/FPM routing still needs acceptance.

**Related:** BUG-0048, TASK-0063, TASK-0066, [DS checkpoint](../development/ds-hardening-checkpoint-ds1b4.md)

---

## KB-0027 - Uncertain Effects Require Reconciliation, Not Blind Retry

**Date:** 2026-12-17 (record date)

**Category:** Implementation Knowledge

**Summary:** The candidate distinguishes queued, confirmed executor success and UNCERTAIN outcomes. Its queue blocks new IDs for an uncertain group until privileged reconciliation, while other groups may continue. The runtime policy and reconciliation adapter remain In Review.

**Operational Consequence:** A nonzero or interrupted started update is not proof of unchanged DNS. Do not erase receipts, restart, reset generations or send a fresh ID to bypass the gate. APPLIED is not independent public-DNS proof.

**Related:** TASK-0065, TASK-0066, [DS checkpoint](../development/ds-hardening-checkpoint-ds1b4.md)

---

## KB-0028 - Detached Provisioning Is Not Publication Durability

**Date:** 2026-12-17 (record date)

**Category:** Implementation Knowledge

**Summary:** DS-1B.4 constructs coherent protected configuration/state and reuses its generation on exact repeat. That does not close DS-1B.3 pre-claim enqueue durability, total occupancy, live promotion or generation-retirement requirements.

**Operational Consequence:** Treat initializer, publisher, journal and installed lifecycle as separate boundaries. Preserve partial/inconsistent state, and resolve durable acknowledgment/admission explicitly before runtime activation.

**Related:** TASK-0062, TASK-0064, [DS checkpoint](../development/ds-hardening-checkpoint-ds1b4.md)

---

## KB-0029 - Documentation Batches Must Preserve the Tested Candidate

**Date:** 2026-12-17 (record date)

**Category:** Engineering Observation

**Summary:** The full documentation export captured an eighteen-path uncommitted DS candidate. A documentation-only batch deliberately changes that scope while preserving source and historical reviews. Earlier selective exports were rejected on metadata changes; the full ZIP supplies reviewable content, not a diagnosis of the metadata cause.

**Operational Consequence:** Use the actual exported bytes, content hashes and explicit before/after path sets. Do not create parallel log/backlog names from stale memory, overwrite historical evidence or remove new documentation to satisfy an older applicator. Test-suite times are not deployment measurements.

**Related:** TASK-0060, TASK-0067, [DS checkpoint](../development/ds-hardening-checkpoint-ds1b4.md)

---

## KB-0030 - Dependency Exceptions Belong to Their Consumers

**Date:** 2026-12-17 (record date)

**Category:** Implementation Knowledge

**Summary:** The original Type 2 preparation failed on PowerDNS sources injected into shared `hostX`. P1 localized the required authenticated source to the dnsdist role, retained explicit Lua service startup and checked runtime before DNAT. Old repository files remaining in Git do not mean the template still consumes them.

**Operational Consequence:** Track source consumption, installed provenance and behavior separately. A narrow working exception is not a platform-wide selector, an exact-version reconstruction guarantee, or permanent security approval. Keep P2/P3 distinct.

**Related:** TASK-0068, TASK-0069, [PHP/P1 checkpoint](../development/platform-hardening-checkpoint-p1.md)

---

## KB-0031 - Acceptance Does Not Transfer Across Changed Execution Paths

**Date:** 2026-12-17 (record date)

**Category:** Engineering Observation

**Summary:** The committed PHP/nginx predecessor passed real Type 2 HTTP authorization checks. The later DS JSON publisher was validated in CLI/detached conditions but was not installed in that FPM path. Similarly, a read-only platform-DNS baseline does not establish authorized DS writes or a complete DNSSEC chain.

**Operational Consequence:** Preserve successful earlier evidence without using it to close a later changed component's acceptance gates. Record direct transcripts, review summaries and master-only reports at their actual confidence level; revalidate current release/governance state only when needed for that operation.

**Related:** TASK-0063, TASK-0067, TASK-0070, [PHP/P1 checkpoint](../development/platform-hardening-checkpoint-p1.md)

---

# Entry Format

New entries use sequential, non-reusable identifiers:

```text
## KB-XXXX - Short Title

**Date:** YYYY-MM-DD

**Category:** Architecture Knowledge | Implementation Knowledge |
Historical Knowledge | Engineering Observation

**Summary:** Durable lesson.

**Operational Consequence:** Optional practical effect.

**Related:** ADRs, tasks, architecture candidates, or documents.
```

---

# Maintenance Policy

- Refine entries when evidence improves; do not silently erase historical context.
- Mark obsolete knowledge as superseded and identify the replacement.
- Move formal decisions into ADRs.
- Move actionable work into the Engineering Backlog.
- Keep measurements tied to their exact test conditions.

---

# Review Status

**Current Status:** In Review

**Next Review:** After the hardening milestone and the next controlled 60/80/100-group benchmark series.
