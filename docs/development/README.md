# Development

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

This directory contains records of engineering work, planning, chronology, immediate actions, and candidate ideas.

These documents describe activity and intent. Durable technical lessons belong in the [`Knowledge Base`](../architecture/KNOWLEDGE-BASE.md), and significant architectural decisions belong under [`../decisions/`](../decisions/README.md).

---

# Documents

| Document | Responsibility |
|---|---|
| [`engineering-log.md`](engineering-log.md) | Chronological record of completed and active engineering sessions |
| [`engineering-backlog.md`](engineering-backlog.md) | Master list of epics, bugs, debt, improvements, features, and documentation work |
| [`roadmap.md`](roadmap.md) | Strategic sequence and milestone outcomes |
| [`branch-consolidation-roadmap.md`](branch-consolidation-roadmap.md) | One agreed R0-R6 sequence, branch ownership, dependencies and acceptance gates |
| [`todo.md`](todo.md) | Short-lived immediate tasks and checks |
| [`ideas.md`](ideas.md) | Uncommitted ideas that may later become backlog items or designs |
| [`project-audit-publication-2026-12-17.md`](project-audit-publication-2026-12-17.md) | Full worktree capture review, public-ref provenance and docs-only publication boundary |
| [`platform-portability-plan.md`](platform-portability-plan.md) | P0/P1 progress reconciled; original live-DS condition and P2/P3 remain open |
| [`platform-hardening-checkpoint-p1.md`](platform-hardening-checkpoint-p1.md) | Committed PHP/P1 predecessor, runtime evidence, DOC-DS-1 closure and adjacent handoff limits |
| [`ds-hardening-checkpoint-ds1b4.md`](ds-hardening-checkpoint-ds1b4.md) | Current DS entry point through DS-1B.4: candidate, evidence, runtime gates and repository boundary |
| [`ds-portal-boundary-ds1a.md`](ds-portal-boundary-ds1a.md) | Historical DS-1A request-boundary review; transport superseded in source by DS-1B.3 |
| [`ds-consumer-contract-ds1b1.md`](ds-consumer-contract-ds1b1.md) | Historical DS-1B.1 contract/compiler review |
| [`ds-queue-worker-ds1b2.md`](ds-queue-worker-ds1b2.md) | Historical DS-1B.2 queue/worker review, including applicator v2 |
| [`ds-portal-queue-ds1b3.md`](ds-portal-queue-ds1b3.md) | Historical DS-1B.3 producer/interoperability review |
| [`ds-provisioning-ds1b4.md`](ds-provisioning-ds1b4.md) | Historical DS-1B.4 detached provisioning review |

---

# Update Rules

- Completed work is recorded in the Engineering Log.
- Confirmed future work receives a Backlog identifier.
- Strategic priority changes update both Roadmap and Backlog.
- To-do entries are removed or promoted when resolved.
- Ideas do not become commitments until reviewed.
- Durable findings are copied into the Knowledge Base rather than left only in the Log.
- Significant accepted design decisions become ADRs.

---

# Status Rules

Backlog work items use:

- Planned;
- In Progress;
- Blocked;
- Completed;
- Deferred.

The section documents themselves remain In Review until the engineering process is explicitly approved.

---

# Current Sequence

The immediate convergence is governed by the
[branch consolidation roadmap](branch-consolidation-roadmap.md): finish hardening,
refresh identity from the chosen `nico` baseline, integrate hardening, finish and
validate identity/reporting, consolidate into `nico`, then retire temporary lines
without losing code or evidence. Institutional promotion to `main` is separately
reviewed. Do not extend the pending baseline promotion without reviewer agreement.

After convergence, resume the existing M3 scalability, M4 routing/RPKI and M5
capability-driven roadmap. These are not silently prerequisites for finishing R1.
TASK-0026 document approval remains separate from successful code or CLI tests.

---

# Review Status

**Current Status:** In Review

**Next Review:** At the start and end of each major engineering phase.
