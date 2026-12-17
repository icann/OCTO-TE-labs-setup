# DS-1B.4 - Detached Provisioning Core

Author: Nicolas Antoniello (Git: 65007)

Record date: 2026-12-17

Status: **In Review - detached provisioning implemented; live installation and activation not delivered**

## 1. Accepted starting evidence

The latest operator transcript reports the checksum-verified readiness helper
`adb43e707fb11080d0c8e5f46047da944fed2d65775e03cc5e34752f2646ebf5`
on `dnsdist-p1-type2`. Observed PHP-FPM 8.3 pool `www` workers had UID/GID 33,
supplementary group 33, and the probe's mount namespace. The isolated PHP CLI
interoperability suite passed 52 methods / 18 subcases with zero skips, using
that producer identity and a root consumer. Both launcher pipeline statuses
were zero; original package hashes remained unchanged.

Evidence reported by the operator:

```text
/root/ds1b4-readiness.c83nc3ua
/root/ds1b4-probe-run.qZ0AF7ok/validation.log
```

The helper enforces PHP 8.3 CLI but the supplied final transcript does not print
its patch version; the preceding full offline run reported PHP 8.3.6 and Python
3.12.3. Do not invent a new version or execution timestamp from this transcript.
The existing full offline evidence remains at
`/root/ds1b3-offline-php83.mEI2hwwm`. No successful preceding condition needs to
be rerun merely to resume work.

The inventory reports the proposed DS configuration/data roots and shared PHP
helper installation directory absent. That is consistent with inactive candidate
work; it is not evidence that the legacy live portal has been secured. The
observed FPM pool has not been proven to receive this LAB's nginx requests.
UID/GID 33 is evidence for this host, not a cross-platform constant.

The latest demonstrated Mac state is `nico-php-hardening`, base
`aefcca91c0a95cd3e63a2ab741af6e059a838a5f`, with 15 pending paths. Keep `nico`,
`nico-auth`, `main` and the pending PR unchanged. No Mac, EC2 or remote Git access
was performed to create this candidate.

## 2. Exact sub-batch scope

| Path | Action | Purpose |
|---|---|---|
| `scripts/dsautomation/ds_provision.py` | Add | One-time detached configuration and state generation; read-only repeat verification |
| `tests/ds/test-provisioning.py` | Add | Private filesystem, error, preservation and generated-context interoperability tests |
| `docs/development/ds-provisioning-ds1b4.md` | Add | Scope, lifecycle, limitations and evidence |

All 15 prior candidate files remain byte-for-byte unchanged. The applicator also
checks the retained protected-input manifest for legacy workers, cron, BIND,
deployment and DNSdist. Expected pending scope after application: **18 files,
two tracked modifications and sixteen untracked additions**. No existing mode
is changed. The existing contract test remains mode 0755.

There is no CLI that installs files into the host, no deployment hook, no
service/timer/cron change, no account creation, no TSIG and no real DNS executor.
Running the library directly exits with an explanatory error. Applying the
repository batch does not create the proposed live directories on EC2.

## 3. Detached API and trust model

`DeploymentSpec(domain, groups, producer_uid, producer_gid)` accepts trusted
privileged configuration, never HTTP or queue input. It normalizes names through
the existing DS-1B.1 scope parser, rejects duplicate/invalid groups, limits the
list to the existing 512-channel bound, and requires non-root numeric producer
UID/GID. One shared producer identity is supported by this candidate. No identity
is selected by hostname, directory name, posted owner or a fixed value of 33.

`prepare(parent_fd, spec)` requires an already-authenticated, caller-owned,
mode-0700 private directory descriptor. It creates an isolated `deployment/`
subtree. It never resolves a host installation pathname. The caller must protect
ancestors and exclude concurrent privileged renames, replacement or permission
changes. Passing an arbitrary fd does not authenticate its origin.

The intended privileged adapter uses root. Non-root use is allowed only for
same-UID/GID offline fixtures. The private parent blocks producer access to the
whole assembly by default. CLI interoperability tests grant temporary traversal
to that **fixture-only parent**, restoring mode 0700 afterward; they do not
change `/root`, a live service directory, or the generated configuration files.

This is configuration/state assembly and validation, not an atomic live promotion
mechanism across `/etc` and `/var`. The later adapter still needs a coordinated
activation and rollback design. Do not copy the detached tree into `/` manually.

## 4. Layout and coherence

The detached parent holds four entries on success:

```text
assembly/                         owner-only 0700
  provision.lock                  0600; persistent, never unlinked
  spec.json                       0600; normalized inputs and generated ID
  complete.json                   0600; written last
  deployment/                     owner:producer-group 0750
    etc/octo-te/ds/
      portal/grpN.json             owner:producer-group 0640
      worker/                     owner-only 0700
        registry.json             0600
    var/lib/octo-te/ds/<generation>/
      channels/grpN/               owner:producer-group 0750
        publish.lock              owner:producer-group 0660
        staging/                  owner:producer-group 0730
        inbox/                    owner:producer-group 0730
      state/                      owner-only 0700
        meta.json
        cursor.json
        writer.lock
        grpN/count.json
        grpN/receipts/
```

Public traversal ancestors are owner:producer-group 0750. Private registry/state
ancestors are 0700 and private files 0600. All are generated in one detached
filesystem; inbox/state must stay on the same filesystem in the later installed
layout. The `worker/` configuration path and `state/` location are new In Review
adapter proposals. The existing PHP context/channel locations and permissions
are preserved exactly.

The portal context uses the exact compact ordered JSON required by DS-1B.3,
with the final LF, canonical domain, group, generation, UID and GID. The worker
registry is generated from the same specification, then parsed with the existing
`read_registry()` implementation. Persistent state is initialized with the
unchanged `initialize_state()`, once during first construction. The existing
worker constructor verifies the resulting registry/state/inbox relationship.

## 5. Lifecycle and conservative failures

First construction acquires a nonblocking persistent provisioning lock, creates
a random 128-bit generation and persists the spec before creating the tree.
It verifies the complete tree before writing `complete.json`. There is no
request/startup-triggered generation rotation, no requester-selected generation,
and no reset, overwrite, recursive cleanup or force-repair option.

An exact repeat reuses the retained generation and verifies metadata/configuration
without rewriting files, changing modes or resetting state. A changed domain,
group set or producer identity is refused. The initializer is not a group-update
API, generation-retirement operation or uncertainty-reconciliation tool.

Incomplete initialization, missing locks/manifests, malformed data, symlinks,
extra static entries, unsafe ownership/modes and persistence errors fail closed.
Partial artifacts remain for review. An interrupted lock-only initialization is
also refused on the next call, not treated as a fresh deployment. A cooperating
second initializer gets a busy error rather than performing concurrent creation.

Verification takes the existing writer lock while inspecting the state skeleton.
If that writer is busy it stops. Retained `active.json` or `claim.json` requires
review: in particular, provisioning cannot clear an UNCERTAIN gate. Normal
terminal receipts, counts, cursor and pending/staged requests are left unchanged.
No inbox or receipts directory is exhaustively enumerated. This bounded structural
check is **not an audit of every retained receipt or proof that counters agree
with complete historical contents**; the existing worker owns receipt validation.

All internal paths use descriptor-relative operations and final-component
no-follow checks. New files use exclusive creation; existing objects are never
chmodded or repaired. Writes and created directories request file/directory
fsync barriers. This is not proof of power-loss survival or an exactly-once system.
It also does not resolve DS-1B.3's separate pre-claim enqueue durability gap.

## 6. Tests and local evidence

The new suite has **40 test methods and 16 parameter subcases**. Thirty-eight
methods are Python/filesystem checks; two optional methods use real PHP CLI.
The PHP tests use the generated contexts/registry/inboxes, not fixtures that
rewrite those artifacts. They relocate only the copied helper's trust root and
configuration-owner constant, then feed replacement/deletion to the unchanged
worker and a synthetic executor using the real DS-only compiler. The root-run
PHP fixtures also check that the producer cannot read the private registry, write
portal contexts, or list the inbox, while retaining inbox write permission.

Local Linux/Python 3.13.5 validation passed all 40 methods / 16 subcases:

- Root consumer, actual PHP CLI producer UID/GID 33, PHP 8.4.24.
- Non-root runner and producer UID/GID 1000 (same-identity fixture).

With PHP absent, 38 methods pass and two are explicitly skipped. Python syntax
is checked against version 3.9; that is not execution on the operator's Python
3.9.6. No new result on EC2/PHP 8.3 or on the Mac is claimed before the operator
runs this candidate.

Coverage includes one-time generation, exact repeat preservation, mismatched
specifications, partial initialization, file/directory sync failures, short writes,
lock contention, bad counters/cursors, symlinks/hardlinks/FIFO, existing queue
entries, terminal receipts and UNCERTAIN preservation. Initial development found
that a test invocation with `php -n` disabled a required extension; the harness
was corrected to use the established CLI configuration with explicit isolation
overrides. No prior PHP production source was changed to make that test pass.

Python network APIs and the real DS executor are blocked. External processes
are restricted to the two optional fixture PHP invocations. Those PHP invocations
disable network/process functions and URL access, and restrict file access to
the temporary tree. These are not real FPM requests or a network sandbox proof.

The preceding contract/queue/portal sources are unchanged. The local application
preflight runs only the **new** suite and checks hashes; it does not repeat the
four already accepted suites. These checks never enter the normal deployment
path. Suite elapsed times are not deployment timing or runtime cost estimates.

## 7. Mac application and remaining acceptance

Use the exact applicator and companion checksum, with `--check-only` before
application, without sudo and without concurrent edits. It requires the exact
branch/base, empty index, 15-path scope, prior hashes and known modes. Only three
new files are published. It verifies the resulting 18-path scope and index hash.
Rollback removes only newly added outputs still matching this invocation's bytes
and modes; pre-existing data and concurrent edits are never reset.

No PHP installation on the Mac is required. Missing PHP is reported as two tests
NOT RUN, not as successful generated-layout interoperability. Successful local
application is not permission to stage, commit, push or deploy the partial DS
remediation. Existing source documents remain historical evidence, unchanged.

Before runtime activation: settle enqueue durability and admission/quotas, bind
actual nginx authentication/FPM execution to the trusted context, define installed
registry/config/state lifecycle and promotion, implement bounded execution and
uncertainty reconciliation, provision per-deployment TSIG, limit BIND grants to
exact DS apices, replace every legacy writer together and define manual/CDS
ordering. Run real service, process-crash and reversible DNS acceptance, then
measure incremental deployment/recurring costs. Do not weaken these gates merely
because assembly or CLI tests pass.

## 8. API references checked

- Python 3.12 descriptor-relative OS operations and synchronization:
  https://docs.python.org/3.12/library/os.html
- Python 3.12 nonblocking file locks:
  https://docs.python.org/3.12/library/fcntl.html

API documentation describes primitives; it does not certify this implementation.
