# Immediate Engineering Tasks

**Status:** In Review

**Last Updated:** 2026-12-18

---

# Purpose

This file contains short-lived immediate actions. Durable work belongs in the Engineering Backlog. Completed items should be removed or transferred to the Engineering Log rather than accumulating here indefinitely.

---

# Documentation Governance

- [ ] Perform TASK-0026 technical review and decide which baseline documents can be promoted from In Review to Approved.
- [ ] Keep the Handbook synchronized with hardening changes and new validation evidence.

---

# Immediate DS Work on nico-php-hardening

- [ ] Define the durable-enqueue/admission contract (TASK-0062), including failure
  windows, lock interaction, capacity, stale staging and UNCERTAIN feedback.
- [ ] Preserve the evidence locations in the
  [DS checkpoint](ds-hardening-checkpoint-ds1b4.md) before future cleanup.
- [ ] Keep the candidate inactive until TASK-0063 through TASK-0067 are accepted.

The DS-1B.3 full/identity checks and the planned split-platform DS-1B.4 checks
are already recorded. Do not rerun them merely to resume work, install PHP on
the Mac for old skipped tests, or reapply superseded applicators. The following
older non-DS actions remain in the backlog; they are not the next commands for
this documentation cut.

---

# Current Hardening Actions

- [ ] Carry WebSSH unified-access ownership into R3; a separately confirmed critical live exposure requires an immediate bounded mitigation, not automatic postponement.
- [ ] Inventory inherited accounts in `hostX`, `rtrX`, shared DNS, routers, validators, and border-router roles.
- [ ] Remove fixed bootstrap credentials and add regression tests for every role.
- [ ] Fix TAYGA/NAT64 teardown and repeated iptables cleanup.
- [ ] Align WireGuard `VPNlistenPort`, DNAT add/delete rules, and CloudFormation Security Group ingress.
- [ ] Move deployment-rejecting configuration validation ahead of the destructive `wipe` path.
- [ ] Decide and implement ownership or preservation semantics for `/var/www/<DOMAIN>/html/grpN/instructions`.
- [ ] Align or derive the GitHub Actions S3 synchronization region from the actual bucket.
- [ ] Create a disposable existing stack and validate `AmiOverride` through a nonexecuted change set.

---

# Documentary Checkpoint - 2026-12-17

The earlier DOC-DS-1/2/3 preparation and application steps are complete.
Documentation commit `fee5c49d3030a789f533cd0e604d83faa9e6b55a` and the four
public trees were verified in the pinned capture. TASK-0072/0073 are complete
only within those documentary scopes. No new export or replay is needed.

- [ ] Continue the local enqueue/admission contract, TASK-0062, following R1.
- [ ] Resolve TASK-0071 before publishing functional code or integration commits.
- [ ] Preserve the thirteen local DS source/test paths; do not merge this dirty worktree.
- [ ] Preserve identity's four local Foundation 1B sources separately; DOC-CONV-1 v2 must leave them outside its Markdown commits. Runtime correction/acceptance remains on the identity workstream.
- [ ] Capture fresh baseline/source/target SHA values only when an integration gate is reached.

Use the [consolidation roadmap](branch-consolidation-roadmap.md) instead of
independent branch plans. Do not modify `nico` or `main` to publish this plan,
activate the queue, delete branches, or count the new docs push as R1 acceptance.

---

# Validation Reminders

- [ ] Use `cloud-init status --long`; do not treat `CREATE_COMPLETE` as readiness.
- [ ] Count LXD instances through `/1.0/instances`, not repeated address rows.
- [ ] Test success, failure, deletion, and immediate name reuse for lifecycle changes.
- [ ] Re-test both `IntegratedInstructions` modes whenever instruction publication or lifecycle ordering changes.
- [ ] Keep platform deployment validation separate from `do-dns-lab.sh` exercise activation.
- [ ] Do not claim Types 3 or 4 production-ready before their known blockers are fixed.
- [ ] Do not raise the 64-group limit before post-hardening capacity tests are complete.

---

# Pending Evidence to Collect

- [ ] Live `AmiOverride` change-set behavior.
- [ ] Post-fix 60-group dnsdist memory and thread measurements.
- [ ] 80/100+ group resolver and full DNS capacity measurements.
- [ ] FORT role memory, storage, RTR, and restart measurements.
- [ ] Routing-only profile behavior with DNS participant services disabled.

---

# Maintenance Rule

When an item becomes durable, move it to:

- [`engineering-backlog.md`](engineering-backlog.md) for planned work;
- [`engineering-log.md`](engineering-log.md) for completed work;
- [`../architecture/KNOWLEDGE-BASE.md`](../architecture/KNOWLEDGE-BASE.md) for a durable lesson;
- [`../decisions/`](../decisions/README.md) for a significant decision.
