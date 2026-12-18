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

# Immediate Branch Alignment

- [ ] Follow the [single consolidation roadmap](branch-consolidation-roadmap.md); hardening R1 is the active dependency, not a merge request now.
- [ ] Preserve the four captured Foundation 1B source files (three modified, one untracked installer); do not stage them with DOC-CONV-1 v2. Before R2 use a clean reviewed integration worktree, refresh from the chosen `nico` baseline, then integrate accepted hardening.
- [ ] Keep FEAT-0041/0042 and ADR-0003/0004 acceptance open; Foundation and a versions manifest are not an enabled SSO/reporting stack.
- [ ] Refer to the historical identity entry as `nico-auth:S-0008` until the explicit R2 identifier mapping.

The following actions remain queued for R3 or for explicit critical mitigation;
they are not permission to bypass R1/R2 or overwrite the pending `nico` promotion.

---

# Current Hardening Actions

- [ ] After R2 integration, review the preserved Foundation 1B installer and fix/test the bootstrap-DNS AWK parser on both DNS paths; revalidate the version manifest, artifact integrity, complete installation, disabled-service boundary and restart behavior. The manifest and local installer already exist; do not recreate them or infer acceptance from their presence.
- [ ] Implement ADR-0004 `lab-version-check` with bounded, non-mutating software and image freshness checks and the recommendation: `Test available updates in a dedicated disposable VM before updating the pinned versions.`
- [ ] Implement `deploy-platform.sh`, `lab-report`, and concise success/failure reporting after the Foundation 1B software baseline is stable.
- [ ] Integrate `<DOMAIN>` and `webssh.<DOMAIN>` only after the standalone identity foundation passes.
- [ ] Inventory inherited accounts in `hostX`, `rtrX`, shared DNS, routers, validators, and border-router roles.
- [ ] Remove fixed bootstrap credentials and add regression tests for every role.
- [ ] Fix TAYGA/NAT64 teardown and repeated iptables cleanup.
- [ ] Align WireGuard `VPNlistenPort`, DNAT add/delete rules, and CloudFormation Security Group ingress.
- [ ] Move deployment-rejecting configuration validation ahead of the destructive `wipe` path.
- [ ] Decide and implement ownership or preservation semantics for `/var/www/<DOMAIN>/html/grpN/instructions`.
- [ ] Align or derive the GitHub Actions S3 synchronization region from the actual bucket.
- [ ] Create a disposable existing stack and validate `AmiOverride` through a nonexecuted change set.

---

# Validation Reminders

- [ ] Use `cloud-init status --long`; do not treat `CREATE_COMPLETE` as readiness.
- [ ] Count LXD instances through `/1.0/instances`, not repeated address rows.
- [ ] Test success, failure, deletion, and immediate name reuse for lifecycle changes.
- [ ] Re-test both `IntegratedInstructions` modes whenever instruction publication or lifecycle ordering changes.
- [ ] Validate one credential entry per browser/profile, 10-day session expiry, restart persistence, fail-closed behavior, and emergency fallback.
- [ ] Validate ADR-0004 report states, preserved failure status, unavailable freshness sources, installed-pin mismatch, JSON validity, and absence of secrets.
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
