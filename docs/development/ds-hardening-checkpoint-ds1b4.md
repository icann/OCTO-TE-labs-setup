# DS Hardening Checkpoint - Through DS-1B.4

**Status:** In Review

**Last Updated:** 2026-12-17

**Author:** Nicolas Antoniello (Git: 65007)

**Batch:** DOC-DS-1 - documentation reconciliation only

---

# Purpose and Acceptance Boundary

This is the handbook entry point for DS-1A through DS-1B.4 on
`nico-php-hardening`. It consolidates implementation state, operator evidence,
remaining gates and continuity rules. It is not a deployment runbook or an
approval to activate the candidate.

**The candidate is locally implemented; its planned offline and detached checks
are recorded. The live DS write path has not been migrated or accepted.**

The five sub-batch reviews remain unchanged historical records. Their earlier
pending-test wording must be read with the later evidence below; it must not
cause an already successful condition to be rerun simply to resume work.

# Source Snapshot and Repository Boundary

The operator supplied the full `docs/` ZIP and `repository-state.txt`, captured
at **2026-12-17T22:01:09Z**. That is the capture timestamp, not a timestamp for
all preceding tests. The ZIP checksum was verified against its companion file:

```text
3c6f23a3e3172967e0b15d0e826b7c5fd5bfb16524f1149420615ac14517a427
```

The export contains 49 Markdown files and the repository-state report. The
separately supplied state report is byte-identical to the archived copy. This
is an operator-provided snapshot, not a remote inspection or an atomic
filesystem snapshot. It contains documentation, not the full repository.

| Item | Last captured state, before DOC-DS-1 |
|---|---|
| Worktree | `OCTO-TE-labs-setup-php-hardening` on the operator's Mac |
| Branch | `nico-php-hardening` |
| HEAD | `aefcca91c0a95cd3e63a2ab741af6e059a838a5f` |
| Pending paths | 18: two tracked modifications and sixteen untracked additions |
| Staged paths | None in the captured status |
| DS live installation/activation | Not performed by the recorded candidate applications/tests |

The exact full worktree location is recorded in the external continuity records.
DOC-DS-1 intentionally changes documentation scope: eleven existing tracked
Markdown files are updated and this checkpoint is added. A successful local
application therefore produces **30 pending paths: thirteen tracked
modifications and seventeen untracked additions**. That is an expected
post-application state, not a claim that the operator has already applied this
batch. No staging, commit, push, remote branch update or deployment is part of
DOC-DS-1. The HEAD remains unchanged.

The previous eighteen candidate paths, including all five DS reviews, retain
their bytes. Keep `nico`, its pending PR, `main` and `nico-auth` unchanged. The
P2/P3 platform work, identity work, routing recovery and scale work are separate.
The presence of an existing document or an offline PASS does not establish the
current state of GitHub, AWS or a live host.

# Candidate Progression

| Sub-batch | Implemented candidate contribution | Boundary |
|---|---|---|
| [DS-1A](ds-portal-boundary-ds1a.md) | Server-rendered exact-group authority, input validation, CSRF/session rules, truthful responses | Its historical `.DS`/`.DEL` producer was superseded in source by DS-1B.3; the review remains historical. |
| [DS-1B.1](ds-consumer-contract-ds1b1.md) | Independent seven-field JSON contract, DS-only compiler, execution outcomes and explicit teaching-mode CDS parsing | Not an authenticated HTTP boundary, validated parental agent or live writer. |
| [DS-1B.2](ds-queue-worker-ds1b2.md) | Persistent receipts, exclusive claim, shared writer lock, bounded passes and conservative recovery | Inactive library; process containment and privileged reconciliation are not delivered. Applicator v2 corrected a preflight mode expectation, not the core. |
| [DS-1B.3](ds-portal-queue-ds1b3.md) | Protected PHP context, complete closed single-link JSON publication and session readback before publication | Candidate source no longer uses the legacy queue. Live portal/cron migration, pre-claim durability and admission remain open. |
| [DS-1B.4](ds-provisioning-ds1b4.md) | Detached coherent context/registry/inbox/state generation and read-only repeat verification | No host installer, live promotion, deployment hook, service activation or TSIG provisioning. |

The deployment base already contains the preceding localized dnsdist/P1 work;
this documentary cut neither revalidates its external package/security status
nor upgrades prior DNS frontend evidence into acceptance of the new write path.
The [platform portability plan](platform-portability-plan.md) remains the
separate P0-P3 workstream record; its original open checkboxes are not closed
by this DS-only reconciliation.

# Operator Evidence Matrix

| Evidence condition | Environment / identity | Recorded result | Limitation |
|---|---|---|---|
| Original DS-1A portal | EC2, PHP 8.3.6 CLI | 68 cases passed | Historical producer version; not current FPM acceptance. |
| DS-1B.1 contract | Mac Python 3.9.6; EC2 Python 3.12.3 | 39 methods / 131 subcases passed | Synthetic execution boundary; no real DNS. |
| DS-1B.2 queue | Mac Python 3.9.6; EC2 Python 3.12.3 | 54 methods / 38 subcases passed | Filesystem/locking fixtures, not live recovery acceptance. |
| DS-1B.3 full package | EC2 PHP 8.3.6 CLI / Python 3.12.3, worker and producer UID 0 | Contract 39/131; queue 54/38; portal 68 cases; interoperability 52/18 with zero skips | Root/root run does not establish privilege separation. |
| DS-1B.3 distinct-identity check | EC2, root consumer; isolated PHP CLI using observed FPM identity 33:33 | 52 methods / 18 subcases, zero skips; inputs unchanged | Not an actual FPM request or proof of nginx-to-pool mapping. |
| DS-1B.4 Mac application | Darwin / Python 3.9.6, non-root; PHP absent | 38 methods passed, 2 PHP methods skipped; 16 subcases | The two skipped methods were not passed on the Mac. |
| DS-1B.4 generated-layout PHP | EC2 PHP 8.3.6 CLI / Python 3.12.3; root consumer, producer 33:33 | 2 methods passed, zero skips, both pipeline exit codes zero; inputs unchanged | Generated artifacts with synthetic executor, not live BIND/FPM. |

The two selected DS-1B.4 methods are
`test_php_generated_context_replace_to_worker` and
`test_php_generated_context_delete_to_worker`. Together with the earlier Mac
condition they complete the planned split-platform checks; **this is not a
full forty-method run on either operator environment**.

Method counts, parameter subcases and portal cases are different counters. Do
not add them into a coverage percentage or count check-only/application reruns
as different tests. Preparation fixtures run by the assistant are not operator
acceptance. Suite timings, including the reported 0.299 seconds for the selected
PHP methods, are not deployment or recurring-worker performance measurements.

The readiness inventory observed PHP-FPM 8.3 pool `www` with UID/GID 33 and the
probe's mount namespace. This is a host observation, not a fixed cross-platform
identity, proof of nginx routing, or a guarantee that future service settings
are unchanged. PHP CLI processes are real test processes; only the DNS executor
is synthetic in the cross-component tests.

# Trust, State and Lifecycle Invariants

- The rendered endpoint supplies group/domain scope. The worker uses its
  independently trusted registry/channel mapping. Posted owners, headers,
  filenames and JSON labels are not independent authorization. A shared PHP UID
  remains trusted across its accessible channels; no compromise isolation is
  claimed for that shared process.
- `202` means accepted for processing, not applied in DNS. `APPLIED` reflects a
  confirmed executor result, not independent public-DNS validation. A started
  operation with an unconfirmed outcome is `UNCERTAIN`, not proof that DNS is
  unchanged. The candidate gate blocks fresh IDs as well as retries for that
  group until privileged reconciliation; the policy remains In Review.
- The deployment generation is created once during controlled initialization
  and reused on exact repeat. The initializer is not a repair, group-update,
  retirement or unblock API. Do not erase receipts, reset a generation or copy
  a detached tree into live `/etc` and `/var` paths to bypass these boundaries.
- Teaching-mode CDS parsing does not authenticate a child or implement a
  validated parental agent. Empty authoritative CDS is no action, not deletion.
  Manual/CDS ordering and trust need an explicit coordinated decision. Group DS
  writes in the LAB parent remain separate from the LAB apex DS in Route 53.
- Whole-file and directory synchronization in detached provisioning does not
  close the PHP producer's separate pre-claim publication gap. Permissions,
  admission and durability must change through an explicit contract, not an
  incidental provisioning change.

# Remaining Gates and Next Work

The parent remediation remains **In Progress**. Planned checks completed for
individual building blocks must not be relabeled as full runtime acceptance.
The [Engineering Backlog](engineering-backlog.md) owns the actionable work:

| Item | Required outcome before the relevant gate can close |
|---|---|
| BUG-0048 | Coordinate the complete group-DS trust-boundary remediation; keep all legacy writers within scope. |
| TASK-0060 | Review this documentation batch and its application result; do not promote documents or code automatically. |
| TASK-0061 | Preserve the completed offline/detached evidence above without broadening its claims. |
| TASK-0062 | Define durable enqueue acknowledgment, failure/uncertain outcomes, occupancy/byte limits, saturation, stale-stage handling and blocked-group feedback. |
| TASK-0063 | Validate actual nginx authentication, FPM pool selection, sessions, identities, permissions and namespaces. |
| TASK-0064 | Implement coherent installed registry/context/state lifecycle, controlled promotion/rollback and generation retirement without erasing replay history. |
| TASK-0065 | Implement bounded DNS execution, child-process containment and privileged uncertainty reconciliation. |
| TASK-0066 | Generate TSIG once per deployment, use protected files and exact-apex DS-only BIND grants, migrate every legacy writer and define manual/CDS trust and ordering. |
| TASK-0067 | Run integrated failure/recovery and reversible DNS acceptance, then compare deployment and recurring-worker costs. |

**Immediate next design:** the enqueue/admission contract (TASK-0062), before
another functional patch or live-promotion command. Document failure windows,
publication/writer-lock interaction, capacity accounting, abandoned staging,
retained-ID capacity and UNCERTAIN behavior. Do not grant the producer access
to private recovery state merely to report capacity or blocked status.

No unrelated identity, routing, ULA or scale decision is reopened here. Security
controls stay in place while incremental cost is measured. Regression suites
remain maintenance checks, never new normal-deployment steps.

# Evidence Locations and Handling

These are reported paths on the operator's machines, not copies of remote
files included in this handbook or a guarantee of their present availability.
Preserve raw logs and recovery records before future VM cleanup.

| Evidence | Reported location |
|---|---|
| DS-1A PHP 8.3 | `/root/ds1a-offline-php83.eg97B6/` |
| DS-1B.3 full offline package | `/root/ds1b3-offline-php83.mEI2hwwm/` |
| Distinct-identity readiness | `/root/ds1b4-readiness.c83nc3ua/` |
| Readiness launcher | `/root/ds1b4-probe-run.qZ0AF7ok/validation.log` |
| DS-1B.4 Mac application | `~/Downloads/octo-te-ds1b4-run.UkNNMe/` |
| DS-1B.4 generated-layout PHP | `/root/ds1b4-generated-php83.rtrhJMD1/validation.log` |
| Generated-layout summary | `/root/ds1b4-generated-php83.rtrhJMD1/results/summary.json` |

The established administration convention for the designated test host is
SSH/SCP as `ubuntu` on port `8484` to
`ec2-dnsdist-p1-type2.te-labs.training`, then `sudo -i` only for a reviewed
privileged action. Transfers arrive under `/home/ubuntu` and are checked before
execution. This is historical operating context, not a new connection command,
current host-key verification or permission to transfer secrets.

# Provenance and Historical Reviews

The primary new evidence is the operator's terminal transcripts, including the
DS-1B.3 full run, distinct-identity readiness, DS-1B.4 Mac application and the two
generated-layout PHP methods. The external acceptance checkpoints and
`OCTO-TE-DS-Hardening-Consolidated-Through-DS1B4-2026-12-17.md` are derived
continuity records, not independent remote observations. The uploaded full docs
archive supplies the actual handbook bytes for DOC-DS-1.

The relative links in Candidate Progression point to all five unchanged reviews.
Their original scope, sources and acceptance limits remain readable. No new ADR
is created: ADR-0003/0004 are reserved for the separate identity workstream;
[ADR-0005](../decisions/ADR-0005-portable-platform-and-dependency-policy.md)
remains In Review and is not implemented wholesale by this cut.

The companion batch manifest records exact before/after documentation hashes,
protected source hashes, input ZIP digest and expected pending-path sets. Those
hashes are content checks, not an authorship or security certification. Future
applicators must explicitly account for DOC-DS-1 rather than expecting the older
eighteen-path worktree. Do not replay superseded applicators or remove these
documentary changes just to satisfy an obsolete preflight.

# Review Status

**Current Status:** In Review

**Next Review:** After the operator applies DOC-DS-1 and before implementing the
enqueue/admission contract. Documentation approval, code publication and runtime
activation are separate decisions.
