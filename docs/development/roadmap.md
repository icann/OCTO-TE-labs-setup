# Engineering Roadmap

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

The roadmap defines the strategic sequence for understanding, hardening, scaling, restoring, and evolving OCTO-TE Labs. Detailed work items are maintained in [`engineering-backlog.md`](engineering-backlog.md).

---

# Roadmap Principles

- Understand and document current behavior before redesigning it.
- Correct security and lifecycle risks before increasing exposure or scale.
- Recover measurable capacity rather than relying on historical claims alone.
- Restore routing and RPKI with the same regression depth used for DNS.
- Preserve working behavior while moving toward capability-driven orchestration.
- Keep the Handbook synchronized with code and test evidence.

---

# Current Position

```text
M0 Architecture foundation                 Completed
M1 Current implementation baseline         Completed
M2 Deployment and security hardening       In Progress
M3 Scalability recovery                    Planned
M4 Routing and RPKI recovery               Planned
M5 Capability-driven platform evolution    Planned
```

The order reflects the agreement reached after the August 2026 DNS, lifecycle, and scalability investigations. A production-blocking issue can be addressed earlier when necessary.

---

# Active M2 Convergence

The [branch consolidation roadmap](branch-consolidation-roadmap.md) is the
canonical execution sequence for the active hardening and identity work:
R0 publication boundary; R1 complete hardening; R2 refresh `nico-auth` from `nico`
and integrate accepted hardening; R3 finish identity and associated reporting;
R4 consolidate into `nico`; R5 retire temporary development lines; R6 separately
promote the reviewed consolidated release to `main`.

The maintainer confirmed `nico` as the development base, not another temporary
feature branch. The older pending `nico`-to-`main` approval is a separate delivery.
No merge is requested by this plan; the current hardening worktree retains thirteen
local runtime/test paths. The detailed R1/R3 gates prevent premature completion,
while M3/M4/M5 remain subsequent work rather than an unlimited hardening scope.

Identity also retains four local Foundation 1B source changes, including an
unpublished installer. They remain preserved and unaccepted; see the local
candidate evidence in the canonical roadmap. DOC-CONV-1 v2 is documentation
only and does not require either candidate worktree to be clean.

---

# M0 - Architecture Foundation

**Related:** Sprint 0, ADR-0001

**Status:** Completed

## Outcomes

- Handbook structure established.
- Engineering principles documented.
- Knowledge Base, Engineering Log, Backlog, and ADR process introduced.
- Capability-oriented conceptual architecture established.

---

# M1 - Current Implementation Baseline

**Related:** EPIC-001

**Status:** Completed

**Review State:** Baseline documents remain In Review under TASK-0026 until explicit approval decisions are made.

## Objective

Create an evidence-based reference for the current AWS, Ubuntu, LXD, DNS, orchestration, network, lifecycle, and profile behavior.

## Completed Outcomes

- CloudFormation and cloud-init lifecycle documented.
- Shared DNS service separation restored and validated.
- Lab Types 1 and 2 deployed and regression-tested.
- DNSSEC publication, validation, cleanup, and name reuse tested.
- Hyphenated DNS labels tested end to end.
- 60-group resolver baseline measured.
- dnsdist profile-awareness corrected and measured.
- AMI pinning mechanism added for exceptional stack updates.
- Core, network, service, AWS, LXD, naming, addressing, port, and software documentation refreshed.
- Institutional memory, engineering tracking, the decisions index, and ADR-0002 refreshed.
- Remaining architecture, design, navigation, and acronym documents completed.
- Global metadata, relative-link, code-fence, placeholder, index-coverage, and consistency validation completed.

## Review Follow-up

- Perform TASK-0026 technical review before promoting any document to Approved.
- Keep the baseline synchronized with implementation and validation changes introduced during hardening.

---

# M2 - Deployment and Security Hardening

**Related:** EPIC-004

**Status:** In Progress

## Objective

Make normal deployment, internal redeployment, failure handling, and deletion secure, idempotent, reproducible, and understandable.

## Completed Entry Work

As preparatory work for M2, the following items were completed and validated before the primary security changes:

- optional integrated instructions with explicit `YES` and `NO` behavior;
- grouped and labeled CloudFormation parameters;
- a verified Quick Create path with editable `LAB-YYYYMMDD-LOCATION` prefill;
- active-region guidance that separates stack location from S3 template location;
- complete `DnsName` length and syntax guidance;
- immediate delete-and-recreate testing with DNS, DNSSEC, and HTTPS recovery.

## Committed PHP/P1 Work - Recorded December 2026

The hardening branch already includes the PHP/nginx authorization/runtime hotfix,
bounded HTTP checks, P0 policy and P1 localized dnsdist source/startup. A fresh
Type 2 platform baseline and internal DNS checks are recorded in the
[PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md). They do not establish
live DS-writing acceptance or close the other M2 findings. P2 centralization
and P3 reporting remain planned under TASK-0068/0069. Other-branch identity and
main-promotion statements are historical handoff boundaries, not merged code
or current remote approval; see TASK-0070.

## DS Candidate Checkpoint - 2026-12-17

BUG-0048 is In Progress on `nico-php-hardening`. DS-1A through DS-1B.4 are
implemented locally with the planned offline and detached checks recorded,
including PHP 8.3 CLI with producer UID/GID 33 and a root consumer. No new live
DS writer or installed queue has been accepted. See the
[DS checkpoint](ds-hardening-checkpoint-ds1b4.md) for the split-platform matrix.

DOC-DS-1 documentary application is complete (TASK-0060); this follow-up closes
pre-DS documentary gaps. The immediate sequence is now enqueue/admission
contract (TASK-0062), coordinated runtime gates
(TASK-0063 through TASK-0066), and integrated acceptance/cost evidence
(TASK-0067). This does not change the separate identity/portability branches or
promote M2 to Completed. No design-only capacity or durability policy is treated
as implemented.

## Newly Registered Lifecycle Findings

- enabled-instruction source validation must move ahead of the destructive `wipe`;
- generated instruction-path ownership or preservation semantics require an explicit design;
- the S3 publication workflow region should match or derive from the actual bucket region.

## Priority Order

The following is the broader pre-existing M2 order. The branch-local DS sequence
and open gates are specified above; these older findings are not closed here.

1. Protect the active WebSSH endpoint.
2. Eliminate fixed bootstrap credentials and verify role-specific rotation.
3. Make NAT64 and iptables cleanup idempotent.
4. Align WireGuard parameterization, DNAT, and Security Group ingress.
5. Correct lifecycle parser and start/stop defects.
6. Reduce secret-bearing and excessively verbose logs.
7. Pin or cache external dependencies and modernize the documentation toolchain.
8. Add readiness signaling and automated validation.
9. Modernize SOA serial handling and remove legacy workflow artifacts.

## Exit Criteria

- No fixed default credentials remain in deployable templates or roles.
- WebSSH has an explicit, tested access-control model.
- Repeated wipe/delete operations succeed without invalid-command or missing-rule errors.
- A failed internal deployment is clearly represented and diagnosable.
- External dependencies are versioned or controlled sufficiently for reproducible tests.
- A live `AmiOverride` change-set test is complete.
- All deployment-rejecting configuration checks run before destructive cleanup.
- Generated-content ownership and preservation rules are explicit and tested.
- Publication tooling uses an aligned or derived S3 region.
- Group DS remediation has closed TASK-0062 through TASK-0067, including durable
  admission, real FPM, all writers, DNS authorization and comparable cost evidence;
  offline tests alone do not meet this criterion.

---

# M3 - Scalability Recovery

**Related:** EPIC-005

**Status:** Planned

## Objective

Recover and quantify 100+ group support without sacrificing service correctness, security, or cleanup reliability.

## Planned Outcomes

- Central supported-capacity parameter rather than scattered `64` constants.
- Generated and validated host route configuration.
- On-demand group bridges and containers with later expansion support.
- Controlled 60, 80, 100, and higher group benchmarks.
- Capacity matrix for resolver, full DNS, and RPKI profiles.
- Role-specific resource limits.
- Dynamic per-deployment ULA policy.
- Clear instance-size recommendations backed by evidence.

## Exit Criteria

- At least one 100+ group deployment completes and passes functional validation.
- Memory, CPU, storage, network, dnsdist, LXD, and cleanup measurements are recorded.
- The supported group limit is raised only to an evidence-backed value.

---

# M4 - Routing and RPKI Recovery

**Related:** EPIC-002

**Status:** Planned

## Objective

Restore the original routing and secure-routing training capability on the current platform baseline.

## Planned Outcomes

- Lab Type 3 flag mismatch corrected.
- Group RPKI template naming corrected.
- WireGuard ingress and DNAT fully parameterized.
- Routing-only profile available without unnecessary participant DNS services.
- BGP, Anycast, shared/global RPKI, group RPKI, RTR, VPN, and cleanup tested.
- FORT memory, storage, data freshness, and restart behavior measured.
- Original and current routing architectures compared and documented.

## Exit Criteria

- Types 3 and 4 complete end-to-end regression tests.
- Routing/RPKI profiles have capacity and resource guidance.
- Public exposure and credentials pass hardening review.

---

# M5 - Capability-Driven Platform Evolution

**Related:** EPIC-003, AC-0001 through AC-0004

**Status:** Planned

## Objective

Move from numeric Lab Types and implicit shell globals toward explicit capabilities, dependencies, and named training profiles.

## Potential Outcomes

- stable capability taxonomy;
- declarative role and dependency graph;
- instructor-facing profile selection;
- generated deployment and validation plans;
- clearer separation of platform, participant, security, and operational capabilities;
- migration path that preserves existing profiles.

## Entry Criteria

This milestone should not begin implementation until:

- the current baseline is reviewed;
- security/lifecycle hardening is complete;
- scale behavior is measured;
- routing/RPKI requirements are restored and understood.

---

# Governance

Review the roadmap:

- after each milestone;
- when an ADR is approved;
- when a production-blocking issue changes the sequence;
- when new requirements materially change capacity or training scope.

Update both this roadmap and the Backlog when priorities change.

---

# Review Status

**Current Status:** In Review

**Next Review:** After the DS enqueue/admission contract and each subsequent runtime gate; document approval remains independent.
