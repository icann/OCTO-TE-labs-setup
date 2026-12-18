# OCTO-TE Labs Architecture & Engineering Handbook

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

The OCTO-TE Labs Architecture & Engineering Handbook is the primary engineering reference for the OCTO-TE Labs platform.

It documents:

- the conceptual architecture;
- the verified deployment and orchestration lifecycle;
- the current implementation;
- stable technical reference information;
- architecture decisions;
- future design proposals;
- engineering history, backlog, roadmap, and accumulated knowledge.

Participant-facing exercises are maintained separately. The repository root [`README.md`](../README.md) is the operational deployment guide.

---

# Documentation Principles

The Handbook follows these principles:

- Architecture drives engineering.
- Capabilities drive architecture.
- Current behavior is documented from evidence.
- Current implementation, future design, and historical context remain separate.
- Significant decisions are preserved as ADRs.
- Known limitations are documented rather than hidden.
- Every document has one primary responsibility.
- Security, cleanup, reproducibility, and scalability are architecture concerns.

Detailed principles are in [`architecture/ENGINEERING-PRINCIPLES.md`](architecture/ENGINEERING-PRINCIPLES.md).

---

# Handbook Organization

| Section | Responsibility |
|---|---|
| [`architecture/`](architecture/README.md) | Conceptual architecture, deployment, orchestration, networks, capabilities, services, implementation, principles, and knowledge base |
| [`reference/`](reference/README.md) | Exact names, addresses, ports, AWS resources, software, container platform, and lab profiles |
| [`decisions/`](decisions/README.md) | Architecture Decision Records |
| [`design/`](design/README.md) | Proposed future architecture that is not yet the current implementation |
| [`development/`](development/README.md) | Engineering log, backlog, roadmap, ideas, and immediate tasks |
| [`diagrams/`](diagrams/README.md) | Diagrams that support the written documentation |

---

# Development Convergence - Confirmed Direction

The [branch consolidation roadmap](development/branch-consolidation-roadmap.md)
sets the agreed route: complete `nico-php-hardening`, refresh `nico-auth` from the
chosen `nico` baseline, integrate hardening, finish identity/reporting, and return
the accepted combined result to `nico`. `main` remains the institutional upstream.
The earlier `nico`-to-`main` promotion is maintainer-reported as awaiting approval;
this documentation alignment does not add work to either of those branches.
Implementation, validation, source publication and live activation are separate.

---

# Recommended Reading Paths

## New maintainer

1. [`architecture/00-architecture-map.md`](architecture/00-architecture-map.md)
2. [`architecture/01-overview.md`](architecture/01-overview.md)
3. [`architecture/02-deployment-flow.md`](architecture/02-deployment-flow.md)
4. [`architecture/03-orchestrator.md`](architecture/03-orchestrator.md)
5. [`architecture/04-network-topology.md`](architecture/04-network-topology.md)
6. [`architecture/08-implementation.md`](architecture/08-implementation.md)
7. [`architecture/KNOWLEDGE-BASE.md`](architecture/KNOWLEDGE-BASE.md)

## Operator preparing a lab

1. [`../README.md`](../README.md)
2. [`reference/lab-types.md`](reference/lab-types.md)
3. [`reference/dns-naming.md`](reference/dns-naming.md)
4. [`reference/network-addressing.md`](reference/network-addressing.md)
5. [`reference/ports.md`](reference/ports.md)
6. [`architecture/02-deployment-flow.md`](architecture/02-deployment-flow.md)

## Engineer planning a change

1. [`architecture/ENGINEERING-PRINCIPLES.md`](architecture/ENGINEERING-PRINCIPLES.md)
2. [`decisions/`](decisions/README.md)
3. [`development/engineering-backlog.md`](development/engineering-backlog.md)
4. [`architecture/KNOWLEDGE-BASE.md`](architecture/KNOWLEDGE-BASE.md)
5. [`design/`](design/README.md)
6. the affected implementation files

## Routing and RPKI recovery

1. [`architecture/06-routing-capabilities.md`](architecture/06-routing-capabilities.md)
2. [`reference/lab-types.md`](reference/lab-types.md)
3. [`design/future-routing.md`](design/future-routing.md)
4. [`development/engineering-backlog.md`](development/engineering-backlog.md)
5. [`reference/ports.md`](reference/ports.md)

---

# Project Capture and Publication Review - 2026-12-17

The [project audit and publication boundary](development/project-audit-publication-2026-12-17.md)
compares the full captured worktree with its recorded HEAD object inventory,
records observed public branch identifiers, and identifies the remaining
earlier cross-branch comparison limit. The later pinned comparison and confirmed
convergence are recorded in the [consolidation roadmap](development/branch-consolidation-roadmap.md). It includes the root README and the captured
push-to-S3 workflow. This is a static review, not runtime acceptance or a release.

---

# DS Workstream Checkpoint - 2026-12-17

Start with [DS hardening through DS-1B.4](development/ds-hardening-checkpoint-ds1b4.md)
for the current branch-local candidate, operator evidence and remaining gates.
The actual export contains `engineering-log.md` and `engineering-backlog.md`;
no parallel `session-log.md` or `backlog.md` is introduced.

On `nico-php-hardening`, the candidate is implemented and its planned offline/
detached checks are recorded. It is not a live DS remediation or a release.
The full docs capture identifies base
`aefcca91c0a95cd3e63a2ab741af6e059a838a5f` and eighteen pending paths before
DOC-DS-1. The documentation batch intentionally expands that scope without
changing code, runtime configuration or the five historical reviews.

Keep `nico`, its PR, `main` and `nico-auth` unchanged. The immediate DS work is
durable enqueue/admission design, not another repeat of successful tests. The
historical implementation baseline below remains useful within its dated scope;
it does not certify the new DS write path or current remote/service state.

---

# PHP/P1 and Adjacent Workstream Checkpoint

The [PHP/P1 checkpoint](development/platform-hardening-checkpoint-p1.md) records
the committed predecessor to DS, later Type 2/runtime evidence, DOC-DS-1 local
application and historical identity/publication handoff boundaries. P1 is not
fully accepted for live DS operations, and P2/P3 remain planned. DOC-DS-2 closes
these documentary gaps without claiming current remote state or release approval.

---

# Current Verified Implementation Baseline

The historical Handbook baseline was reconciled on 2026-08-31 and extended
through implementation commit `dc719a4` with deployment tests completed on
2026-09-01. DOC-DS-1 records the later DS candidate separately; it does not
re-run or extend every baseline claim to December.

The verified baseline includes:

- CloudFormation provisioning of a dual-stack EC2 lab host;
- separate shared DNS roles for frontend, platform authority, exercise authority, and RPZ distribution;
- Lab Type 1 and Lab Type 2 deployment and internal redeployment;
- IPv4 and IPv6 DNS service;
- DNSSEC key generation, DS publication, external validation, and stack-delete cleanup;
- HTTPS and WebSSH publication;
- optional shared `labuser` password;
- optional integrated instructions, validated in both `YES` and `NO` modes;
- CloudFormation parameter grouping and friendly labels in the console;
- a verified Quick Create path with editable `LAB-YYYYMMDD-LOCATION` stack-name prefill and an explicit active-region warning;
- DNS labels containing interior hyphens, with combined 3-32 character and syntax guidance;
- immediate delete/recreate of the same lab name, including observed transient local DNS-cache convergence;
- an optional AMI pinning mechanism for deliberate stack updates; the template path is validated, while live update-change-set validation remains pending;
- resolver scalability testing at 60 groups;
- documentation of the original implementation's demonstrated operation above 100 groups.

Routing profiles, RPKI profiles, higher group counts, NAT64 lifecycle, WebSSH access control, credential hardening, and external dependency reproducibility remain active engineering work.

---

# Documentation Status

## Handbook Root

| Document | Status |
|---|---|
| Handbook README | In Review |
| [Handbook Changelog](CHANGELOG.md) | In Review |

## Architecture

| Document | Status |
|---|---|
| Architecture Map | In Review |
| Platform Overview | In Review |
| Deployment Flow | In Review |
| Orchestration Architecture | In Review |
| Network Topology | In Review |
| DNS Capabilities | In Review |
| Routing Capabilities | In Review |
| Platform Services | In Review |
| Current Implementation | In Review |
| Engineering Principles | In Review |
| Knowledge Base | In Review |

## Reference

| Document | Status |
|---|---|
| Acronyms | In Review |
| AWS Resources | In Review |
| AWS Services | In Review |
| Container Naming | In Review |
| DNS Naming | In Review |
| Laboratory Profiles and Types | In Review |
| Container Platform Reference | In Review |
| Network Addressing | In Review |
| Ports and Protocols | In Review |
| Software Stack | In Review |

## Decisions

| Document | Status |
|---|---|
| ADR-0001 - Architecture-Driven Engineering | In Review |
| ADR-0002 - Shared DNS Service Separation | In Review |
| [ADR-0005 - Portable Platform and Dependency Policy](decisions/ADR-0005-portable-platform-and-dependency-policy.md) | In Review; separate policy workstream |

## Future Design

| Document | Status |
|---|---|
| Future Capabilities | Draft |
| Future Modularity | Draft |
| Future Orchestrator | Draft |
| Future Routing Architecture | Draft |

## Development and Diagrams

| Document | Status |
|---|---|
| Engineering Log | In Review |
| Engineering Backlog | In Review |
| Roadmap | In Review |
| Immediate To-do | In Review |
| Ideas | Draft |
| [DS hardening checkpoint](development/ds-hardening-checkpoint-ds1b4.md) | In Review; no live activation approval |
| [DS sub-batch reviews](development/README.md) | In Review; unchanged historical evidence |
| [Platform portability plan](development/platform-portability-plan.md) | In Review; P1 progress and remaining DS/P2/P3 acceptance distinguished |
| [PHP/P1 checkpoint](development/platform-hardening-checkpoint-p1.md) | In Review; committed baseline, runtime evidence and handoff limitations |
| Deployment Flow Diagram | In Review |
| Network Topology Diagram | In Review |

Updated documents remain **In Review** until explicit approval. Future designs remain **Draft** until a proposal is reviewed and accepted through the appropriate decision process.

---

# Document Status Lifecycle

| Status | Meaning |
|---|---|
| Draft | Initial content or future design that is not yet accepted as the current reference |
| In Review | Technically developed and awaiting review or approval |
| Approved | Accepted as the current reference |
| Deprecated | Retained for historical reasons but no longer current |

ADRs additionally use `Superseded` and `Rejected` as described in [`decisions/README.md`](decisions/README.md).

---

# Engineering Workflow

```text
Idea
  -> Architecture or Design
  -> Documentation
  -> Analysis
  -> Implementation
  -> Validation
  -> Knowledge Base
  -> Release
```

For an implementation change:

1. establish current behavior from code and tests;
2. identify the architectural and security impact;
3. record or update relevant decisions and backlog items;
4. implement the smallest coherent change;
5. validate intended behavior, failure behavior, and cleanup;
6. update architecture, reference, log, backlog, and changelog as appropriate.

---

# Current Engineering Sequence

The agreed sequence after the August 2026 DNS and lifecycle validation is:

1. perform deployment and security hardening;
2. recover and quantify higher scalability;
3. continue routing and RPKI recovery;
4. advance capability-driven orchestration design.

The documentation reconciliation represented by Batches 1-4 is complete and establishes the baseline for the hardening phase. Baseline documents remain In Review until explicit technical approval; that governance review does not block beginning hardening. A production-blocking defect can still interrupt this sequence.

---

# Scope Boundaries

The Handbook intentionally distinguishes:

- **Architecture:** stable structure and relationships;
- **Implementation:** how the current branch realizes that architecture;
- **Reference:** exact names, addresses, ports, software, and profile mappings;
- **Design:** future proposals;
- **Decisions:** reviewed rationale and consequences;
- **Development:** chronology and work planning;
- **Training material:** participant exercises maintained outside this Handbook.

---

# Review Status

**Current Status:** In Review

**Next Review:** DS enqueue/admission contract and its scoped implementation; documentation governance and runtime activation remain separate.
