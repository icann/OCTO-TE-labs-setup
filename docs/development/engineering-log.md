# Engineering Log

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

The Engineering Log records the chronological evolution of OCTO-TE Labs. It preserves objectives, completed work, validation evidence, implementation commits, and the next engineering step.

The Knowledge Base stores durable lessons. The Backlog stores work still to be done. This log records what happened and when.

---

# Entry S-0001 - Architecture Foundation

**Date:** 2026-07-31

**Sprint:** Sprint 0 - Architecture Foundation

**Status:** Completed

## Objective

Establish the engineering methodology and create the Architecture & Engineering Handbook.

## Work Completed

- Created the documentation hierarchy under `docs/`.
- Established Architecture, Reference, Design, Development, Decisions, and Diagrams sections.
- Defined engineering principles and the architecture-driven workflow.
- Established English as the Handbook language.
- Added stable engineering identifiers and document status rules.
- Created ADR-0001, the Knowledge Base, Engineering Log, Engineering Backlog, and initial roadmap.
- Recorded AC-0001 through AC-0004 for later evaluation.

## Outcome

The Handbook became the primary engineering reference and EPIC-001 began with a lifecycle-first analysis of the current platform.

---

# Entry S-0002 - DNS Architecture Restoration and Validation

**Date:** 2026-08-23

**Sprint:** Sprint 1 - Current Implementation Baseline

**Status:** Completed

## Objective

Restore and verify the DNS platform roles before continuing the broader architecture and scalability review.

## Work Completed

- Confirmed `dnsdist` as the public DNS frontend at `100.64.0.53`.
- Restored `ns1` as the platform authoritative service at `100.64.0.54`.
- Separated exercise authority into `auth-exercise` at `.55-.57`.
- Added `auth-rpz` at `.58` and validated RPZ transfer to `resolv1`.
- Preserved the participant-authoritative roles `grpN-soa`, `grpN-ns1`, and `grpN-ns2` for full DNS profiles.
- Verified IPv4 and IPv6 SOA responses through direct group servers and the public frontend.
- Verified RPZ policies including NXDOMAIN, NODATA, local-data rewrite, and DROP.
- Confirmed that participant DNS daemons are activated separately through `do-dns-lab.sh`.

## Validation Evidence

Lab Type 2 was verified with three groups, and `do-dns-lab.sh 2` was used to activate and test Group 2 independently without rebuilding the EC2 host.

## Engineering Decisions

The shared frontend, platform authority, exercise authority, and RPZ authority are separate architectural roles. This decision is formalized in ADR-0002.

## Next Work

Compare current capacity behavior with the original implementation and establish a measurable scalability baseline.

---

# Entry S-0003 - Scalability Audit and 60-Group Baseline

**Date:** 2026-08-23

**Sprint:** Sprint 1 - Current Implementation Baseline

**Status:** Completed

## Objective

Understand the original high-scale design, measure the current implementation, and identify the principal capacity constraints before raising the 64-group limit.

## Historical Comparison

The original implementation:

- prepared host interfaces, routes, kernel limits, and LXC parameters for high scale;
- created per-group bridges and containers during deployment;
- retained the `extra` network;
- was tested with more than 100 full groups and more than 700 containers on a 128 GiB host.

The current implementation retains prepared routes through group 200 but limits orchestration to 64 groups.

## Test Environment

- 8 vCPU threads;
- approximately 59 GiB RAM;
- 10 GiB swap;
- approximately 495 GiB root filesystem;
- Lab Type 1 with 60 groups.

## Verified Final State

- 247 real LXD instances;
- 244 running;
- 3 stopped base templates;
- approximately 30 GiB memory used and 29 GiB available;
- negligible swap use.

The correct instance count was obtained through the LXD API rather than by parsing repeated address rows from default `lxc list` output.

## Key Finding

`dnsdist` incorrectly created 240 group-authoritative downstream objects for a resolver-only profile. With the platform backend, the total was 241 `newServer()` objects, approximately 6.1 GiB RSS, and 263 threads.

## Outcome

The host demonstrated that a 60-group resolver deployment fits in the current test instance, but the result could not be used as a final scale limit because the `dnsdist` configuration was incorrect and full DNS/RPKI profiles have different costs.

## Next Work

Make `dnsdist` generation profile-aware, then repeat controlled scale tests.

---

# Entry S-0004 - CloudFormation Lifecycle Hardening

**Date:** 2026-08-30

**Sprint:** Sprint 1 - Current Implementation Baseline

**Status:** Completed

## Objective

Make concurrent stacks and stack deletion safe, including deployments that fail after CloudFormation reports success.

## Work Completed

### IAM role collision

Removed the fixed `RoleName` from the IPv6 Lambda role so multiple stacks no longer collide on a global IAM role name.

**Commit:** `58d8884` - Avoid IAM role name conflict across lab stacks

### DS cleanup

Added a CloudFormation custom resource that deletes the lab apex DS created by EC2-side automation.

The cleanup is idempotent:

- delete the DS when present;
- return success when absent;
- operate independently of the EC2 instance.

**Commit:** `f37fc40` - Clean up lab DS record on stack deletion

## Validation Evidence

- DS existence was verified directly in Route 53 and through validating resolvers.
- Stack deletion removed DS, NS, glue, and `ec2-` records.
- The same `DnsName` was recreated immediately and published a new valid DS.
- Deletion worked from both the AWS CLI and the CloudFormation console.
- Cleanup also succeeded for a stack whose internal cloud-init failed before completion. That failure occurred before DS publication, validating the no-DS idempotent path.

## Additional Finding

A change set against an older stack attempted to replace the EC2 instance because the `LatestUbuntu` SSM target had moved to a newer AMI.

## Next Work

Provide an optional AMI pinning parameter and continue profile-aware deployment fixes.

---

# Entry S-0005 - Profile-Aware dnsdist, DNS Labels, and AMI Pinning

**Date:** 2026-08-31

**Sprint:** Sprint 1 - Current Implementation Baseline

**Status:** Completed

## Objective

Remove unnecessary resolver-profile resources, support valid DNS labels containing hyphens, and provide a safe AMI override for exceptional stack updates.

## dnsdist Fix

Group authoritative pools are now generated only when `StudentAuth=YES`.

**Commit:** `6cce2d6` - Skip group authoritative dnsdist pools when disabled

### Validation

Lab Type 1, 3 groups:

- 1 `newServer()`;
- 23 threads;
- 39,024 KiB RSS;
- 142,467,072 bytes cgroup memory.

The same EC2 host redeployed internally as Lab Type 2, 3 groups:

- 13 `newServer()` objects;
- 35 threads;
- 358,872 KiB RSS;
- 472,236,032 bytes cgroup memory.

The expected formula for Type 2 is four group backends per group plus one platform backend.

## Hyphenated DNS Names

CloudFormation now accepts lowercase DNS labels containing interior hyphens and rejects invalid leading or trailing hyphens.

**Commit:** `482c8e4` - Allow hyphens in lab DNS names

A `dns-test` stack validated:

- CloudFormation and cloud-init;
- BIND zone loading;
- public A, AAAA, NS, and DS;
- external DNSSEC validation through 1.1.1.1 and 8.8.8.8;
- HTTPS and WebSSH;
- complete Route 53 cleanup.

## AMI Pinning

Added optional `AmiOverride`. It is empty for normal creation and can pin an existing stack to its current AMI during an exceptional update.

**Commit:** `b9ce623` - Allow pinning AMI for stack updates

The template path was validated. A live disposable-stack change-set test remains pending because no suitable existing stack was available.

## Next Work

Reconcile the Handbook with the verified implementation and record the hardening backlog.

---

# Entry S-0006 - Handbook Reconciliation and Hardening Discovery

**Date:** 2026-08-31

**Sprint:** Sprint 1 - Current Implementation Baseline

**Status:** Completed

## Objective

Replace July placeholders with evidence-based architecture, reference, development, and decision documentation.

## Completed Documentation Batches

### Batch 1 - Core deployment and architecture

**Commit:** `bdf70b3` - Refresh core deployment and architecture documentation

Updated:

- repository operational README;
- Handbook README and changelog;
- deployment flow;
- orchestration architecture;
- current implementation;
- DNS naming;
- Lab Type reference.

### Batch 2 - Network and platform services

**Commit:** `44fd0e5` - Refresh network and platform service documentation

Updated:

- network topology;
- DNS capabilities;
- platform services;
- deployment and network diagrams;
- AWS, LXD, naming, addressing, ports, and software references.

### Batch 3 - Institutional memory and decisions

**Commit:** `d273970` - Refresh engineering records and add DNS service ADR

Updated:

- Knowledge Base;
- Engineering Log;
- Engineering Backlog;
- Roadmap;
- immediate To-do;
- Ideas;
- decisions index;
- ADR-0002.

The batch was validated for metadata, relative links, code fences, identifier consistency, and required engineering evidence.

### Batch 4 - Architecture completion, future design, and navigation

Updated:

- Architecture Map and Platform Overview;
- Routing Capabilities;
- Engineering Principles;
- ADR-0001 review metadata and cross references;
- future capability, modularity, orchestrator, and routing designs;
- section navigation READMEs;
- acronym reference;
- Handbook status and changelog summaries.

The complete Handbook was validated for global metadata, relative links, code fences, placeholder removal, index coverage, identifier consistency, and current-phase state.

## Hardening Findings Registered

The documentation audit confirmed:

- no nginx Basic Authentication on the active `webssh.<DOMAIN>` virtual host;
- fixed bootstrap credentials `sysadm:icannws` and `rtradm:icannws` with incomplete rotation;
- invalid TAYGA teardown behavior and non-idempotent iptables cleanup;
- hard-coded WireGuard DNAT on UDP/36456 despite `VPNlistenPort`;
- missing WireGuard ingress in the CloudFormation security group;
- Lab Type 3 `StudentAuthServers`/`StudentAuth` mismatch;
- `RPKIfortX`/`fortX` mismatch in group validator creation;
- excessive and secret-bearing deployment logs;
- external dependency reproducibility risks;
- Jekyll/Bundler/Sass technical debt;
- SOA serials starting at `1`;
- legacy `%KSK_ARN%` workflow substitution;
- group delegations generated even when participant authority is disabled.

## Outcome

The four-batch Handbook reconciliation is complete. Current-state documents are substantive and remain In Review pending technical approval; future-design documents remain Draft. The resulting baseline is sufficient to begin deployment and security hardening.

## Current Work

EPIC-004 deployment and security hardening is now the active engineering phase, beginning with WebSSH access control and elimination of fixed bootstrap credentials.

---

# Entry S-0007 - Integrated Instructions and CloudFormation Operator UX

**Date:** 2026-09-01

**Sprint:** EPIC-004 - Deployment and Security Hardening

**Status:** Completed

## Objective

Make integrated participant instructions optional, improve the CloudFormation creation experience, clarify DNS-name validation, and verify the complete lifecycle before beginning the primary EPIC-004 security work.

## Work Completed

- Added `IntegratedInstructions=YES/NO` independently of numeric Lab Type.
- Preserved the integrated archive source as the separate `labInstructions` parameter.
- Made `NO` omit the group-page link, skip the Jekyll pipeline, and remove the reserved per-group instruction path.
- Added backward-compatible defaulting to `YES` for older configuration files.
- Grouped and labeled all twelve CloudFormation parameters by operator task.
- Verified a Quick Create path with editable `LAB-YYYYMMDD-LOCATION` prefill; the URL does not encode a stack region, so the active CloudFormation console region controls deployment.
- Clarified the 3-32 character `DnsName` policy and complete constraint message.

## Implementation Commits

- `0a8832c` - Add optional integrated lab instructions.
- `6793da4` - Group CloudFormation deployment parameters.
- `51e3d71` - Clarify DNS name validation guidance.
- `dc719a4` - Include DNS name length in validation message.

## Validation Evidence

### IntegratedInstructions=NO

A three-group Lab Type 1 deployment completed with `cloud-init` status `done` and no errors. The generated configuration contained `IntegratedInstructions="NO"`; no group instruction directories or links existed, and the instruction/Jekyll log markers were absent.

### IntegratedInstructions=YES

A matching three-group Lab Type 1 deployment completed cleanly. All three group instruction directories and links existed, and the instruction-generation start and completion markers appeared in the cloud-init log.

### Lifecycle and DNS

The lab deployment for `testing.te-labs.training` was deleted and recreated with the same DNS name. The new deployment restored A, AAAA, NS, DS, HTTPS, and a valid DNSSEC chain. A workstation resolver briefly returned AAAA but no A before converging; 1.1.1.1, 8.8.8.8, and the authoritative trace were correct. The test did not isolate the resolver's internal caching mechanism.

### DnsName and Console UX

- `in` was rejected by the 3-character minimum.
- `-testing` was rejected by the label syntax.
- `in-nico` was accepted.
- The final message describes length, allowed characters, and start/end requirements.
- Quick Create displayed the grouped form and pre-filled `LAB-YYYYMMDD-LOCATION`.

## Additional Findings

- `--deploy` performs `wipe` before the empty enabled-instruction source check inside `deploy()`.
- `IntegratedInstructions=NO` removes the per-group instruction path without an ownership marker.
- The publication workflow declares S3 region `us-east-2`, while the current `nico` bucket reports `us-east-1`.

## Documentation

**Commit:** `9e37720` - Document integrated instructions and deployment UX

The operational README and current-state architecture/reference documents were updated before this institutional-record batch.

## Outcome

The optional instruction capability and CloudFormation operator UX are validated. The newly discovered lifecycle and publication issues are registered for EPIC-004 rather than hidden by the successful functional tests.

## Next Work

Begin EPIC-004 with the agreed critical security work: protect the active WebSSH endpoint and eliminate fixed bootstrap credentials. Address destructive preflight ordering as part of lifecycle hardening.

---

# Entry S-0008 - DS Hardening Through Detached Provisioning

**Record Date:** 2026-12-17

**Sprint:** EPIC-004 - Deployment and Security Hardening

**Status:** In Progress - candidate checks completed; runtime remediation open

## Evidence Boundary

This entry records operator-supplied results and the full documentation export
captured at `2026-12-17T22:01:09Z`. The record date is not an invented timestamp
for each test. The branch is `nico-php-hardening`, base
`aefcca91c0a95cd3e63a2ab741af6e059a838a5f`. The capture shows eighteen pending
paths, no staged files and no candidate commit. No current remote branch or
service state was queried for this entry.

## Candidate Work and Tests

- DS-1A introduced the server-derived group boundary and CSRF/session handling.
- DS-1B.1 introduced the independent JSON contract and DS-only compiler.
- DS-1B.2 introduced the persistent queue and recovery core; applicator v2
  corrected the expected mode of the already executable contract test.
- DS-1B.3 replaced the candidate producer's legacy transport with JSON and
  verified session persistence before publication. Its four suites passed on
  EC2/PHP 8.3.6; a separate 52-method/18-subcase run used producer UID/GID 33
  with a root consumer.
- DS-1B.4 introduced detached configuration/state assembly. The Mac passed
  38 Python/filesystem methods and 16 subcases, omitting two PHP methods. Those
  two methods then passed on EC2/PHP 8.3.6, producer 33:33 and root consumer,
  with no skips and unchanged package inputs.

The detailed [checkpoint](ds-hardening-checkpoint-ds1b4.md) records per-suite
counts, environments, evidence locations and limitations. Synthetic DNS
execution is not BIND acceptance. Split-platform checks are not a full suite
run on each platform. Successful check-only and application passes are not
separate coverage counts.

## Documentation Reconciliation

DOC-DS-1 links the five unchanged historical reviews, adds the consolidated
checkpoint and updates the log, backlog, roadmap, immediate tasks, knowledge
base, navigation and DS architecture boundaries. It preserves the original
eighteen candidate paths. Its expected post-application scope is thirty pending
paths; actual application must be confirmed by the operator's output.

## Outcome and Next Work

The planned offline/detached evidence is complete within its stated scope.
BUG-0048 remains In Progress. Define durable enqueue acknowledgment and bounded
admission under TASK-0062 before another functional patch. Runtime provisioning,
real FPM/authentication, executor containment, reconciliation, TSIG/BIND/CDS,
coordinated writer migration, crash acceptance and incremental cost remain open.
Keep the other worktrees/branches and existing DNSdist evidence unchanged. No
staging, commit, push or activation is authorized by this log entry.

---

# Entry S-0009 - PHP/P1 Retrospective and DOC-DS-1 Application Closure

**Date:** 2026-12-17 (record date; prior work and supplied application transcript)

**Status:** Completed

**Scope:** Documentary reconciliation; not release or runtime approval.

## Recorded Work

The later audit identified a pre-DS gap: the P0 plan still treated P1 as future
work and the software reference still placed the three PowerDNS sources in
shared `hostX`. The committed hardening base instead has a localized dnsdist
source, persistent explicit Lua selection and runtime checks before DNAT.
The Type 2 baseline records working PHP/nginx authorization and listeners;
the internal DNS transcript records fourteen read-only checks. Public DNS,
publication and adjacent-workstream statements are retained with their weaker
historical-master provenance, not relabeled as newly inspected remote state.

The supplied DOC-DS-1 application transcript reports eleven Markdown
replacements and one addition, all previous eighteen candidate inputs unchanged,
fifty Markdown files and 232 relative links checked, and thirty pending paths
(thirteen tracked modifications, seventeen untracked additions). Two links to
the root README remain outside the supplied export. No DS suite, staging,
commit, push, service or deployment operation occurred. TASK-0060 local
application is complete; TASK-0026 technical/governance review remains open.

## Evidence and Continuity

DOC-DS-1 logs: `~/Downloads/octo-te-doc-ds1-run.Syc48w/`.
Recovery: `octo-te-doc-ds1-backup._ylr30ck` beneath that directory.
The [PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md) records the source
hierarchy, earlier runtime evidence, timing limits and separate `nico-auth` /
main-promotion handoff. DOC-DS-2 is a prepared follow-up over that exact state,
not an already-applied result of this log entry. S-0001 through S-0008 and the
five historical DS reviews are preserved.

## Remaining Work

P1's original live DS add/delete/cross-group acceptance remains BUG-0048 work.
P2/P3, real FPM execution of the new candidate, enqueue/admission, promotion,
TSIG/BIND/CDS and cost evidence remain open. The next DS design step remains
TASK-0062. No completed condition is rerun merely to update the handbook.

---

# Entry S-0010 - Full Capture Review and Documentary Publication Boundary

**Date:** 2026-12-17 (record date; export public-ref observation at 22:49:50 UTC)

**Status:** In Progress

**Scope:** Static review and documentation preparation; no code change or runtime acceptance.

## Evidence and Findings

The operator confirmed DOC-DS-2 application: thirteen Markdown replacements and
one addition; 34 pending paths (16 tracked modifications and 18 untracked additions).
Logs are under `~/Downloads/octo-te-doc-ds2-run.MvC41c/`, including recovery
subdirectory `octo-te-doc-ds2-backup._q5bbof4`. These are reported locations,
not independently downloaded evidence.

The subsequent full project export passed its SHA-256 and internal manifest
checks: 135 copied, 12 redacted and 3 omitted source paths. Seven redacted copies
were recovered only by matching exact original hashes from prior artifacts.
The review distinguished 108 exact HEAD matches, 16 modified originals, 18 new
paths, five still-redacted originals and three omitted paths. No omitted secret
was reconstructed. The captured public hardening ref equals local HEAD;
`nico` differs from its older local branch ref. Other public branch trees were
not retrievable here, so their complete content comparison remains TASK-0072.

The newly inspected root README lacked the DS candidate boundary. The workflow
has unrestricted push-to-S3 synchronization, not an isolated documentation
publication. Static lifecycle review also confirms missing nginx/WebSSH starts
alongside the already tracked generic resolver/authoritative start call.
The [project audit](project-audit-publication-2026-12-17.md) maps evidence,
known defects and remaining limitations. No DS regression was rerun.

## Planned Publication

DOC-DS-3 prepares ten Markdown replacements and one addition, preserving code,
configuration and historical reviews. It must be applied and verified locally
before a documentation-only commit/push to `nico-php-hardening`. Thirteen runtime
and test paths remain uncommitted. The proposed commit includes `[skip actions]`
to avoid the captured push-triggered S3 workflow; no merge, force push or workflow
edit is authorized. Neither application nor publication is claimed by this entry.

Record their actual results outside the worktree; the next substantive DS work
is TASK-0062. Publication of Markdown is not approval of unfinished functionality.

---

# Entry S-0011 - Confirmed Branch Consolidation Direction

**Record date:** 2026-12-18 (America/Montevideo)

**Status:** In Progress - documentary alignment prepared; publication requires operator evidence.

The maintainer confirmed `nico` as the development baseline and consolidation
target, `nico-auth` as temporary unified-identity work, and `nico-php-hardening`
as temporary hardening initiated after the PHP security issue. A previously
submitted `nico`-to-`main` promotion awaits another project member's approval,
according to the maintainer; its current PR status/rules were not independently
reverified in this entry. The baseline promotion and future consolidated release
must remain separate deliveries unless reviewers explicitly agree otherwise.

The [canonical roadmap](branch-consolidation-roadmap.md) fixes R0-R6: publication
boundary; complete hardening; refresh identity from nico and integrate hardening;
complete identity/reporting; consolidate into nico; safely retire temporary lines;
separately approve institutional promotion. It does not execute any of those gates.

The public snapshot at 2026-12-17 21:02:12 -03:00 verifies the four listed trees
and the documentation-only `fee5c49...` commit (25 Markdown changes, zero runtime
paths). Thirteen hardening source/test files remain local. TASK-0072's captured
comparison and TASK-0073's prior publication are complete, not runtime or merge
acceptance. The empty captured Actions result is not direct proof of unchanged S3.

Use `nico-auth:S-0008` and `nico-php-hardening:S-0008` until R2 explicitly maps
both histories. No earlier log entry is edited to erase its original pending-work
statements. The identity version manifest already exists publicly. A separate
local capture on 2026-12-18 identifies Foundation 1B implementation in four
uncommitted files, including `scripts/identity/install-software.sh`. Its presence
is now documented without declaring acceptance. The isolated bootstrap-DNS AWK
program still fails on synthetic input with the reviewed `awk`; the complete
installer was not executed. DOC-CONV-1 v2 preserves that candidate byte-for-byte,
without staging it or fixing its runtime logic. No ADR is renumbered or allocated
here. The previous attempt stopped at the identity preflight before applying or
publishing this alignment on either branch.

Record this branch-specific documentation commit and push results externally.
Do not create another checkpoint-only batch to claim this planned push happened.
The next functional activity is local hardening TASK-0062; TASK-0071 precedes
substantive code publication. No suite or runtime acceptance was repeated.

---

# Engineering Log Index

| Entry | Date | Summary | Status |
|---|---|---|---|
| S-0001 | 2026-07-31 | Architecture foundation | Completed |
| S-0002 | 2026-08-23 | DNS architecture restoration and validation | Completed |
| S-0003 | 2026-08-23 | Scalability audit and 60-group baseline | Completed |
| S-0004 | 2026-08-30 | CloudFormation lifecycle hardening | Completed |
| S-0005 | 2026-08-31 | dnsdist, DNS-label, and AMI improvements | Completed |
| S-0006 | 2026-08-31 | Handbook reconciliation and hardening discovery | Completed |
| S-0007 | 2026-09-01 | Integrated instructions and CloudFormation operator UX | Completed |
| S-0008 | 2026-12-17 (record date) | DS candidate through DS-1B.4; offline/detached checks, runtime gates open | In Progress |
| S-0009 | 2026-12-17 (record date) | PHP/P1 retrospective and confirmed DOC-DS-1 local application; runtime gates separate | Completed |
| S-0010 | 2026-12-17 (record date) | Full capture audit, DOC-DS-2 result and scoped documentary publication preparation | In Progress |
| S-0011 | 2026-12-18 (record date) | Confirmed R0-R6 convergence, pinned comparison closure and branch-scoped log policy | In Progress |

---

# Review Status

**Current Status:** In Review

**Next Review:** At the next R1/R2 evidence change; retain publication results outside the worktree and historical entries intact.
