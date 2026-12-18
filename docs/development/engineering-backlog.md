# Engineering Backlog

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

The Engineering Backlog is the authoritative list of planned, active, blocked, deferred, and recently completed engineering work for OCTO-TE Labs.

The Engineering Log records what happened. The Knowledge Base preserves durable lessons. This backlog defines what still needs to be done.

---

# Work Item Model

| Prefix | Type |
|---|---|
| EPIC | Coordinated body of work |
| TASK | Analysis, validation, or documentation task |
| BUG | Confirmed implementation defect |
| TD | Technical debt |
| IMP | Improvement to existing behavior |
| FEAT | New functionality |

Identifiers are never reused.

## Status Values

- Planned
- In Progress
- Blocked
- Completed
- Deferred

## Priority Values

- Critical
- High
- Medium
- Low

---

# Current Execution Order

Use the [branch consolidation roadmap](branch-consolidation-roadmap.md) for the
active M2 sequence: finish `nico-php-hardening`; refresh `nico-auth` from the chosen
`nico` baseline; integrate accepted hardening; finish identity/reporting; consolidate
into `nico`; retire temporary development lines; promote to `main` separately.
The existing baseline promotion must keep its agreed review scope.

Hardening TASK-0062 is the next local design step. TASK-0071 must establish the
publication boundary before a substantive code/integration push. R1 completion
depends on the DS runtime gates and required security/lifecycle fixes, not SSO.
R3 must retest authorization/CSRF under SSO. Do not reopen unchanged accepted
tests merely to resume work, or count mock/CLI evidence as live acceptance.

The broader order after consolidation remains scalability, routing/RPKI, then
capability-driven evolution. TASK-0026 technical approval is separate. A critical
active exposure requires a bounded mitigation rather than waiting for all of R3.

---

# EPIC-001 - Current Architecture Baseline

**Status:** Completed

**Objective:** Make the current platform understandable through evidence-based architecture, reference, decision, and development documentation.

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TASK-0010 | Architecture | High | Completed | Analyze the deployment lifecycle from repository publication through stack deletion. |
| TASK-0011 | Documentation | High | Completed | Document the deployment lifecycle. |
| TASK-0012 | Architecture | High | Completed | Analyze `setup-lab.sh` and supporting modules. |
| TASK-0013 | Documentation | High | Completed | Document the orchestration architecture. |
| TASK-0014 | Architecture | High | Completed | Identify service and script dependencies and produce deployment diagrams. |
| TASK-0015 | Documentation | High | Completed | Document the current network topology and addressing model. |
| TASK-0016 | Documentation | High | Completed | Document DNS capabilities, platform services, AWS, LXD, ports, software, and naming. |
| TASK-0017 | Documentation | High | Completed | Replace the root operational guide and core reference placeholders. |
| TASK-0018 | Documentation | High | Completed | Update Knowledge Base, Engineering Log, Backlog, Roadmap, Ideas, To-do, and ADR-0002. |
| TASK-0019 | Documentation | High | Completed | Complete Batch 4 navigation, remaining architecture/design documents, and global consistency validation. |
| TASK-0026 | Review | Medium | Planned | Perform technical review and decide which baseline documents can be promoted from In Review to Approved. |

## Completion Criteria

EPIC-001 completes when:

- no current-behavior document remains a July placeholder;
- all verified architecture and known defects are traceable;
- relative links and metadata pass automated validation;
- current implementation and future design are clearly separated;
- a maintainer can understand the lifecycle without reading every shell script first.

---

# EPIC-004 - Deployment and Security Hardening

**Status:** In Progress

**Execution Order:** Current

**Objective:** Remove security risks, make lifecycle operations idempotent, improve reproducibility, and reduce operational ambiguity before broader scale and routing use.

## Operator Experience and Instructions
| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| FEAT-0040 | Feature | Medium | Completed | Add `IntegratedInstructions=YES/NO` as a cross-profile option controlling the complete integrated instruction pipeline. |
| IMP-0044 | Improvement | Medium | Completed | Group and label CloudFormation parameters and verify a Quick Create path with editable stack-name prefill and active-region guidance. |
| IMP-0045 | Improvement | Low | Completed | Clarify the complete 3-32 character `DnsName` validation policy and console message. |
| TASK-0040 | Validation | High | Completed | Validate integrated-instruction `YES` and `NO` deployments, immediate lab DNS-name reuse, HTTPS, DNS, and DNSSEC recovery. |
| IMP-0046 | Improvement | Medium | Planned | Define explicit ownership or preservation semantics for `/var/www/<DOMAIN>/html/grpN/instructions`; the current `NO` path removes it unconditionally. |

## Security and Access

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| BUG-0040 | Bug | Critical | Planned | Add authentication and appropriate access controls to the active `webssh.<DOMAIN>` nginx virtual host. |
| BUG-0041 | Bug | Critical | Planned | Eliminate fixed bootstrap credentials `sysadm:icannws` and `rtradm:icannws`; verify removal or rotation in every template and role. |
| TD-0040 | Technical Debt | High | Planned | Prevent passwords, VPN values, and other secrets from being printed to deployment logs. |
| IMP-0040 | Improvement | Medium | Planned | Define a least-privilege and exposure review for every public port and service. |

## Group DS Hardening - Branch-Local Candidate

This workstream is active on `nico-php-hardening`. The earlier WebSSH/credential
priorities remain separate; their status is not closed or revalidated here.
Candidate checks and live acceptance are distinct. The five original reviews
remain unchanged; later evidence is consolidated in the
[DS checkpoint](ds-hardening-checkpoint-ds1b4.md).

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| BUG-0048 | Bug | Critical | In Progress | Remediate group-DS request/consumer authorization and coordinated writer trust boundaries; DS-1A through DS-1B.4 are inactive candidates, not a completed live fix. |
| TASK-0060 | Documentation | High | Completed | DOC-DS-1 applied locally: 11 Markdown replacements, 1 addition, 30 pending paths, previous candidate inputs preserved; no Git publication. Document approval remains TASK-0026. |
| TASK-0061 | Validation | High | Completed | Record the planned DS-1A through DS-1B.4 offline/detached conditions and their explicit limits; this completed task is not runtime approval. |
| TASK-0062 | Design | High | Planned | Define durable enqueue acknowledgments, uncertainty windows, occupancy/byte limits, saturation, stale staging, retained-ID capacity and blocked-group feedback. Next DS design step. |
| TASK-0063 | Validation | High | Planned | Prove actual nginx authorization/FPM routing, session persistence, identities, permissions and namespace behavior for the candidate. |
| TASK-0064 | Lifecycle | High | Planned | Implement safe installed registry/context/state provisioning, promotion/rollback and generation retirement without clearing replay history or uncertain gates. |
| TASK-0065 | Execution | High | Planned | Provide bounded DNS execution, child-process containment and privileged reconciliation of uncertain operations. |
| TASK-0066 | Security | Critical | Planned | Provision TSIG once per deployment, restrict BIND grants to exact group apices/type DS, migrate all three legacy writers and define explicit teaching CDS trust/manual ordering. |
| TASK-0067 | Validation | High | Blocked | Complete integrated process-crash/recovery and reversible DNS acceptance, then comparable deployment/recurring-cost measurements; depends on TASK-0062 through TASK-0066. |

No gate is closed by directory creation or a PASS outside its test boundary.
No fixed identity 33, permissions change, queue capacity policy or new ADR is
approved by this table. Maintenance regression suites must not enter normal
deployment execution. Keep P2/P3 portability, routing and scale work separate.

## Committed PHP/P1 Baseline and Separate Follow-up

The [PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md) records the
committed predecessor and scope-limited runtime evidence. P1 source/startup
and platform-DNS checks passed; the original live DS criterion is still covered
by BUG-0048/TASK-0063 through TASK-0067, not silently closed. These results do
not resolve BUG-0040/0041, general dependency reproducibility, or identity cutover.

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TASK-0068 | Platform | High | Planned | Implement P2 central platform/dependency selection and real consumers; preserve reviewed exceptions and unsupported-platform failures. No Ubuntu migration accepted. |
| TASK-0069 | Reporting | Medium | Planned | Coordinate P3 reporting with nico-auth ADR-0004 / FEAT-0042 in R3; reuse measured hardening inputs, avoid duplicate installers, scans and reports; P2/P3 expansion is not silently an R1 blocker. |
| TASK-0070 | Review | High | Planned | Before stable promotion, verify current PR/branch protection, intended tree, publishing destination, backups and permissions; master handoff is not present remote state. |
| TASK-0071 | Publication | High | Planned | Separate review/source pushes from deployment-artifact synchronization; review unrestricted push, mutable action reference, credential injection and S3 delete behavior. The one-time docs-only skip is not a permanent release control. |
| TASK-0072 | Review | High | Completed | Compare the four exact public trees captured 2026-12-17 21:02:12 -03:00; six pairwise inventories and document publication verified with declared omissions/redactions. Snapshot-only; merge/promotion, secrets and runtime acceptance remain separate. |
| TASK-0073 | Documentation | High | Completed | DOC-DS-3 applied and documentation-only commit fee5c49d3030a789f533cd0e604d83faa9e6b55a published: 25 Markdown changes, zero runtime paths; thirteen local source/test paths retained. Public tree verified; not S3/runtime acceptance. |

Identity Foundation and ADR-0003/0004 remain separate `nico-auth` work.
The local capture completed on 2026-12-18 contains four pending Foundation 1B
sources, including an unpublished installer. Preserve them outside DOC-CONV-1 v2;
no final automatic installation PASS is established. The isolated bootstrap-DNS
AWK parser fails on synthetic input; correction/acceptance stays in identity's
functional scope after the hardening integration, not in this docs-only change.

## Consolidation Dependencies - Confirmed Direction

Identifiers below are owned by this hardening backlog until the integrated handbook
is accepted in R2. `nico-auth` retains its existing feature and validation identifiers.
No merge or publication is marked complete merely by this documentary alignment.

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TASK-0074 | Integration | High | Blocked | R1 / hardening: finish TASK-0062 through TASK-0067 and required BUG-0044/0048 fixes; produce accepted integration SHA, recovery instructions and performance evidence. Depends also on TASK-0071 before source push. |
| TASK-0075 | Integration | High | Blocked | R2 / nico-auth: refresh from the chosen nico baseline, integrate accepted hardening, preserve both setup changes and verify merged interactions; depends on TASK-0074 and clean protected worktrees. |
| TASK-0076 | Identity | High | Blocked | R3 / nico-auth: finish FEAT-0041/0042, ADR-0003/0004 and TASK-0042/0044 on the hardened tree, with sessions, authorization, recovery, reporting and performance acceptance; depends on TASK-0075. |
| TASK-0077 | Promotion | High | Blocked | R4-R6 / maintainer: protect the pending baseline PR, consolidate the accepted combined result into nico, preserve all exclusive work before branch retirement, and obtain separate main approval; depends on TASK-0076, TASK-0070/0071 and reviewer agreement. |
| TASK-0078 | Documentation | High | Planned | R2: map nico-auth:S-0008 and nico-php-hardening:S-0008 into the integrated log, preserving both narratives and references; no automatic renumbering or handbook overwrite. |

## Lifecycle and Cleanup

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| BUG-0042 | Bug | High | Planned | Fix NAT64 teardown: remove invalid `tayga --rmmod`, test interface existence, and make repeated cleanup safe. |
| BUG-0043 | Bug | High | Planned | Make iptables add/delete operations idempotent and resolve legacy/nftables ambiguity. |
| BUG-0044 | Bug | High | Planned | Correct and regression-test `start_all()` resolver/authoritative function names and its missing nginx/WebSSH restart calls; the captured stop/start paths are not symmetric. |
| BUG-0045 | Bug | Medium | Planned | Condition `grpN` delegation generation on the presence of participant authoritative capability or explicitly redesign the delegation behavior. |
| BUG-0046 | Bug | Low | Planned | Resolve the historical `-d` option and implement a correct `--help`/usage path. |
| IMP-0041 | Improvement | Medium | Planned | Make NAT64/DNS64 an explicit capability rather than an unconditional platform service. |
| IMP-0042 | Improvement | Medium | Planned | Validate `AmiOverride` with a nonexecuted change set against a disposable existing stack. |
| IMP-0043 | Improvement | High | Planned | Add a CloudFormation readiness signal so stack status can distinguish EC2 creation from internal deployment completion. |
| BUG-0047 | Bug | High | Planned | Move all deployment preflight validation ahead of the destructive `wipe` executed by `--deploy`. |

## Reproducibility and Maintainability

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TD-0041 | Technical Debt | High | Planned | Pin, cache, mirror, or prebake external package and artifact dependencies; define retry behavior. |
| TD-0042 | Technical Debt | Medium | Planned | Stop reinstalling the Jekyll toolchain on every internal redeploy and remove Bundler-root and Sass deprecation warnings. |
| TD-0043 | Technical Debt | Medium | Planned | Replace initial SOA serial `1` with UTC `YYYYMMDDnn` and safe same-day increment logic. |
| TD-0044 | Technical Debt | Low | Planned | Remove or justify the legacy `%KSK_ARN%` substitution from the publication workflow. |
| TD-0045 | Technical Debt | Medium | Planned | Reduce output noise, fix message typos, and add explicit normal/verbose/debug modes. |
| TD-0046 | Technical Debt | Medium | Planned | Introduce automated shell, CloudFormation, configuration, link, and lifecycle validation in CI. |
| TD-0047 | Technical Debt | Low | Planned | Align or derive the S3 synchronization region; the workflow declares `us-east-2` while the current `nico` bucket is in `us-east-1`. |

---

# EPIC-005 - Scalability Recovery

**Status:** Planned

**Objective:** Recover measurable support for 100+ groups while preserving service correctness and predictable host behavior.

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TASK-0050 | Validation | High | Completed | Establish the 60-group Lab Type 1 baseline and correct LXD instance-count methodology. |
| IMP-0050 | Improvement | High | Completed | Stop generating nonexistent group-authoritative `dnsdist` backends when `StudentAuth=NO`. |
| TASK-0051 | Validation | High | Planned | Repeat 60-group testing after the dnsdist fix and run controlled 80/100+ group tests. |
| TASK-0052 | Architecture | High | Planned | Produce a capacity matrix by Lab Type, instance type, CPU, RAM, storage, instance count, and role mix. |
| IMP-0051 | Improvement | High | Planned | Raise and centralize the current 64-group limit after validation. |
| IMP-0052 | Improvement | Medium | Planned | Replace large hand-written route lists with validated generated configuration while preserving prepared capacity. |
| IMP-0053 | Improvement | High | Planned | Support adding groups later by creating only the required bridges, containers, credentials, DNS, and web artifacts. |
| IMP-0054 | Improvement | Medium | Planned | Restore a dynamic RFC 4193 ULA per deployment. |
| IMP-0055 | Improvement | High | Planned | Define role-specific LXD memory/CPU limits, including an 8 GB target ceiling for global RPKI validators when justified. |
| IMP-0056 | Improvement | Medium | Planned | Measure and, if safe, parallelize independent container preparation stages. |

## Historical Target

The original implementation demonstrated more than 100 complete groups and more than 700 containers on a 128 GiB host. The current branch must reproduce equivalent evidence before claiming the same capacity.

---

# EPIC-002 - Routing and RPKI Recovery

**Status:** Planned

**Objective:** Restore and regression-test routing, Anycast, VPN, and RPKI functionality against the current Ubuntu/LXD baseline.

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TASK-0020 | Architecture | High | Planned | Compare current routing/RPKI code with the preserved original implementation and define required parity. |
| BUG-0020 | Bug | High | Planned | Replace `StudentAuthServers` with the implemented `StudentAuth` flag in Lab Type 3. |
| BUG-0021 | Bug | High | Planned | Resolve `RPKIfortX` versus `fortX` in group-validator creation. |
| BUG-0022 | Bug | High | Planned | Align `VPNlistenPort`, WireGuard DNAT add/delete rules, and CloudFormation UDP ingress. |
| TASK-0021 | Validation | High | Planned | Run full Lab Type 3 deployment, BGP, Anycast, shared-validator, VPN, DNS, and cleanup tests. |
| TASK-0022 | Validation | High | Planned | Run full Lab Type 4 deployment, group-validator, BGP, Anycast, VPN, DNS, and cleanup tests. |
| IMP-0020 | Improvement | High | Planned | Restore a routing-only profile/capability that avoids unnecessary DNS participant services. |
| IMP-0021 | Improvement | High | Planned | Validate FORT memory, storage, runtime, ROA data, RTR ports, and restart behavior at scale. |
| IMP-0022 | Improvement | Medium | Planned | Make routing and RPKI dependencies versioned and reproducible. |

---

# EPIC-003 - Capability-Driven Platform Evolution

**Status:** Planned

**Objective:** Replace fixed numeric profile coupling with a capability-driven model after current behavior, hardening, scale, and routing requirements are understood.

| Item | Type | Priority | Status | Description |
|---|---|---:|---|---|
| TASK-0030 | Architecture | Medium | Planned | Finalize the capability taxonomy for DNS, routing, platform, security, and operations. |
| TASK-0031 | Architecture | Medium | Planned | Define dependencies among capabilities and platform roles. |
| TASK-0032 | Design | Medium | Planned | Define instructor-facing Training Profiles as named capability sets. |
| TASK-0033 | Design | Medium | Planned | Design a declarative deployment plan that replaces implicit shell-global ordering. |
| FEAT-0030 | Feature | Medium | Deferred | Implement capability selection only after the design and migration path are approved. |

**Related Candidates:** AC-0001, AC-0002, AC-0003, AC-0004

---

# Recently Completed Implementation Work

| Commit | Result |
|---|---|
| `58d8884` | Removed fixed IAM role naming conflict across stacks |
| `f37fc40` | Added stack-delete DS cleanup |
| `6cce2d6` | Made group-authoritative dnsdist pools conditional |
| `482c8e4` | Allowed validated hyphenated lab DNS labels |
| `b9ce623` | Added optional AMI pinning for stack updates |
| `bdf70b3` | Refreshed core deployment and architecture documentation |
| `44fd0e5` | Refreshed network and platform service documentation |
| `d273970` | Refreshed engineering records and added ADR-0002 |
| `ae4ea99` | Completed the four-batch Architecture & Engineering Handbook reconciliation |
| `0a8832c` | Added optional integrated lab instructions |
| `6793da4` | Grouped and labeled CloudFormation deployment parameters |
| `51e3d71` | Clarified DNS-name validation guidance |
| `dc719a4` | Added the DNS-name length requirement to the validation message |
| `9e37720` | Documented integrated instructions and deployment UX |

---

# Review Status

**Current Status:** In Review

**Next Review:** DOC-DS-3 local application and scoped documentary publication (TASK-0073), then enqueue/admission design (TASK-0062). Runtime, cross-branch and governance gates remain separate.
