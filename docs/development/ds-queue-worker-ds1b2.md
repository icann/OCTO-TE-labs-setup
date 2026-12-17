# DS-1B.2 - Persistent Queue and Worker Core

Author: Nicolas Antoniello (Git: 65007)

Date: 2026-12-16

Status: **In Review - inactive integration building block; not deployable by itself**

## 1. Verified starting point

Continue on `nico-php-hardening`, base commit
`aefcca91c0a95cd3e63a2ab741af6e059a838a5f`.

The operator supplied a successful macOS application log for DS-1B.1. Its
applicator SHA-256 was
`4cd084a105862a6f8ae5ccbf76252996589aff91ea91c67b09944b170c7660da`.
Both preflight and application reported 39 tests and 131 parameter subcases
passing. The worktree then contained exactly eight pending paths: the five DS-1A
paths and the three DS-1B.1 additions, without staging, commit or push.

That operator log supersedes the earlier uncertainty about whether DS-1B.1 had
been applied on the Mac. Do not apply DS-1B.1 again. Preserve the existing
DNSdist/public-DNS evidence and the recorded PHP 8.3.6 CLI result for DS-1A; those
are not repeated by this sub-batch.

The attached DS-1A ZIP and the decoded payload of the supplied DS-1B.1 applicator
were the source inputs. The repository on the Mac was not accessed remotely.
Protected files that are available only as preceding manifest hashes are checked
on the operator's machine; their current bytes were not reconstructed or guessed.

## 2. Exact repository scope

| Path | Action | Role |
|---|---|---|
| `scripts/dsautomation/ds_queue.py` | Add | Trusted registry reader, descriptor-anchored claiming, persistent receipts, shared writer lock, bounded worker pass and conservative recovery |
| `tests/ds/test-queue-worker.py` | Add | Offline filesystem, lock, replay, scope and fault-injection tests using a synthetic executor |
| `docs/development/ds-queue-worker-ds1b2.md` | Add | This design, scope and acceptance record |

All eight existing candidate files remain byte-for-byte unchanged. The
applicator also checks the preceding protected-input manifest, including the
legacy workers, BIND, cron, deployment lifecycle and DNSdist P1 files.

Expected pending worktree after application: **11 paths: two tracked modifications
and nine untracked additions**. `git diff --stat` alone does not inventory the
untracked files. No Git index or ref is written by the applicator.

This adds an executable *library algorithm*, not a live executable worker:
invoking `ds_queue.py` as a script exits with an explanatory error. There is no
CLI adapter, service, cron change, PHP producer change, package installation,
queue creation on the LAB, TSIG provisioning or DNS operation.

## 3. Trust boundary and directory contract

The future privileged adapter supplies already-authenticated, open directory
file descriptors. Opening those descriptors through protected ancestors is an
integration requirement. The library does not claim that an arbitrary descriptor
or path supplied by a requester is trusted.

`read_registry()` reads a worker-owned, mode-0600, single-link regular
`registry.json` under a worker-owned mode-0700 configuration directory. The
registry has exactly `schema`, `domain`, `generation` and `channels`. Each channel
has exactly `group`, `producer_uid` and `producer_gid`. It contains no secret,
requester-selected path, TSIG location or command.

Runtime worker/configuration/state owner must be root in the intended adapter.
Offline fixtures deliberately use the test runner's effective UID instead. An
inbox directory is worker-owned, mode 0730, with its group set to the configured
producer GID. Its ancestors must give the producer the required traversal
permissions without permitting it to replace a channel directory. ACLs, mount
namespaces and actual FPM access still require integration tests.

The adapter binds each descriptor to the group in the trusted registry. That
association must never be derived from a JSON body, HTTP header, posted owner or
requester-selected group. Duplicate/aliased inbox descriptors are rejected.
Inbox and state must be on the same filesystem; there is no cross-device copy
fallback for a claim.

**A shared PHP UID remains a trusted producer across its accessible channels.**
The registry, directory names and file ownership do not establish isolation
against compromise of that shared PHP process. No stronger tenant-isolation
claim is introduced here.

The immutable registry fingerprint binds a state tree to one domain, generation
and channel mapping. It is an integrity identifier, not a MAC or authentication
credential. A registry change requires controlled generation/state lifecycle
coordination, not editing an active registry beneath a running writer.

## 4. Persistent state layout

The following is a relative layout beneath the adapter's private state
descriptor, **not a newly selected production installation path**:

```text
state/
  meta.json
  cursor.json
  writer.lock
  grp1/
    count.json
    active.json          # present while a claim/recovery gate exists
    claim.json           # atomically moved from the group's inbox
    receipts/
      <request-id>.json
  grp2/
    ...
```

The worker-owned state tree and its private subdirectories use mode 0700; files
use mode 0600. Files are opened without following their final symlink. Internal
components are opened relative to pinned directory descriptors, not by resolving
untrusted pathname strings.

`initialize_state()` is an explicit provisioning helper. It refuses a nonempty
state directory. It is not called automatically when the worker opens state. A
missing/corrupt manifest, missing required state, unsafe metadata or an orphan
claim stops processing rather than silently recreating replay history. Partial
initialization is retained for review.

Writes use a private temporary file, a complete write, file `fsync`, atomic
replacement and directory `fsync`. Claiming uses a same-filesystem rename and
syncs both directories before validation/submission. Persistence errors propagate.
A crash can leave an unreferenced `.write-*` temporary file; such a file is never
interpreted as a request or a receipt. Safe cleanup of these exceptional leftovers
belongs to the future maintenance/reconciliation adapter.

These are OS persistence requests, **not proof of power-loss survival**. No
hardware cache, filesystem, reboot or SIGKILL acceptance is claimed. The
production filesystem and its durability behavior must be tested separately.

## 5. Claim, validate, submit and record

One nonblocking `flock` is held across the entire pass, including the executor
callback. Another cooperating writer returns `busy` without processing requests.
The persistent lock file is never unlinked. Future manual and CDS writers must
participate in the same lock **and** respect the same per-group recovery gate;
using only the lock while bypassing the gate would be insufficient.

For a new lower-case 32-hex request ID in a registered inbox:

1. Check retained receipts before considering submission. An existing terminal
   ID is not executed again, even if its body has changed.
2. Reserve one retained-ID slot and persist `active.json` containing the ID taken
   from the claimed filename. The group comes only from the trusted channel.
3. Rename the request to the private `claim.json`, sync the directories, read a
   bounded regular file with the expected producer UID/mode/link count, and
   independently validate the existing DS-1B.1 JSON contract.
4. Persist the `PROCESSING` receipt **before** calling the executor.
5. Persist the terminal result before removing the claim and active marker.

The worker reuses the exact DS-1B.1 parser and fingerprint function. It does not
change DS syntax, digest teaching compatibility, the DS-only compiler, or CDS
trust parsing. It never passes a raw input pathname to an external program.

Receipts contain identifiers, generation, group, state, a fixed reason code,
optional fingerprint and timestamp. They contain neither raw submitted RRsets,
subprocess output nor key material. Rejected requests leave no live DNS action.
Directory objects in an inbox are not recursively removed: a claimed directory
causes cleanup to fail closed and requires privileged review.

## 6. Recovery and an explicit new review decision

| Retained condition | Recovery behavior |
|---|---|
| Active marker with no submission-intent receipt | Record `REJECTED` as interrupted before submission; never call the executor |
| `PROCESSING` after interruption | Record `UNCERTAIN`; never resubmit |
| `APPLIED`, `FAILED` or `REJECTED` with unfinished cleanup | Finish cleanup without repeating the action |
| `UNCERTAIN` | Keep the group blocked, including newly submitted IDs |
| Corrupt receipt/active marker, orphan claim, unsafe state | Fail closed for review; do not infer successful or unchanged DNS |

**New candidate policy, In Review:** an uncertain update blocks subsequent
operations for that group until privileged reconciliation. A restart, fresh
request ID or another POST is not an unblock operation. Other registered groups
may continue. This is deliberately stricter than merely suppressing a retry of
the same ID, and requires explicit operational acceptance before activation.

No automatic unblock/reconcile command is delivered in this batch. Before such a
command is introduced, its acceptance must cover authoritative DNS observation,
any still-running writer process, a durable operator decision and retained
request IDs. Deleting journal files or resetting the generation is not a safe
substitute for reconciliation.

`APPLIED` means that the trusted callback reported confirmed success with exit
code zero. It is not independent DNS/DNSSEC proof. `FAILED` requires the callback
to report that its process was not started. Exceptions, invalid results and
unconfirmed outcomes become `UNCERTAIN`. A `BaseException` interruption leaves
the durable intent for conservative recovery on the next pass.

The callback is explicitly injected; no default `nsupdate` executor is supplied.
The future adapter must use protected TSIG configuration, bounded synchronous
execution and child-process containment. The library does not kill or supervise
processes, and does not claim exactly-once network effects after a worker dies.

## 7. Work bounds, replay retention and remaining limitations

Defaults per pass are 16 handled request names, 256 inspected directory entries,
four inspected entries per channel and a five-second **admission** budget. The
registry allows at most 512 channels. A persisted round-robin cursor advances
between groups when a pass stops early.

The time budget is checked between actions; it cannot preempt a slow filesystem
operation or a callback. No hard end-to-end deadline is promised. The integrating
executor must impose its own timeout and containment. No full directory sorting
or unbounded inbox materialization is used.

Receipts are retained for the active generation, with at most 4096 reserved IDs
per group. Capacity is reserved before claiming; an interrupted reservation can
overcount safely. At capacity, new IDs stop rather than deleting replay history.
Previously retained IDs can still be discarded as replays. This is a bounded
retention policy, **not a completed generation-retirement/pruning service**.

Different IDs with identical DS contents remain different requests: indefinite
content-based suppression would prevent legitimate repeated teaching operations.
The fingerprint does not authenticate the requester or replace retained-ID
replay handling.

Unrecognized names (including legacy `.DS`/`.DEL`) are not imported, executed or
automatically removed. Scan bounds limit one pass's work; they do not guarantee
fairness inside an inbox flooded with malformed names. Producer-side admission
limits, inbox quotas, stale staging cleanup, capacity reporting and operational
backpressure are deployment acceptance requirements. The producer's publication
protocol must also avoid exposing incomplete files or transient extra hardlinks.

## 8. Delivered tests and results

The local Linux/Python 3.13.5 run passed **54 test methods and 38 parameter
subcases**, with zero failures/errors and unchanged source hashes. This was an
effective-UID-0 local fixture run, not execution on the user's Mac or EC2.

The suite exercises the real filesystem operations and real `flock`, including
two competing writer objects and a threaded competition while a callback is
held. It checks same/cross-group scope, strict registries, malformed JSON,
symlinks/hardlinks/FIFOs, file mutation, private directory safety, replay,
capacity, repeated bounded passes, cursor persistence, result semantics and
multiple simulated failure windows before/after submission intent and results.

External process and network APIs are blocked during the suite. The executor is
a synthetic callback; some cases call the real DS compiler, but none call
`execute_plan`, `nsupdate`, `dig` or BIND. A cross-device rejection test uses a
synthetic device mismatch. Thread contention is not a multi-process crash test.

The applicator additionally reruns the existing DS-1B.1 offline contract suite
(39 tests/131 subcases) in a private scratch tree to check compatibility. It does
not rerun the PHP CLI suite or any EC2/DNSdist test. Exact timings, hashes and
platform are retained in the delivered JSON evidence, not treated as deployment
performance measurements.

## 9. Applying on the Mac

Use the companion `apply-octo-te-ds-queue-worker-ds1b2-v2.py` and its SHA-256 file.
Run `--check-only` first from the existing hardening worktree. The applicator
requires the exact branch/base, an empty index, the eight preceding pending
paths, the protected hashes and the exact existing DS-1B.1 file modes.

It tests in temporary fixtures, adds only the three paths listed above and
verifies the resulting eleven-path scope. Repeating it on the exact applied
state is a no-op. Unexpected paths, hashes, staging, branches, commits, symlinks
or partial candidate states are rejected, not repaired. The recovery record is
outside the repository. Rollback removes only additions still matching this
applicator's output; it never resets Git or overwrites previous work.

Do not run it with `sudo`, on EC2, or as a deployment script. Do not stage,
commit, push or deploy this partial candidate as part of these instructions.

## 10. Integration still required

The earlier DS-1A portal producer still writes legacy `.DS`/`.DEL` files in
`/tmp`; this batch intentionally does not connect it to the JSON inboxes. The
live legacy workers and their reported TSIG/CDS weaknesses are unchanged.

The coordinated follow-up must provision the protected configuration/queue/state
layout, adapt the PHP producer, establish real nginx/FPM identity and permissions,
provide the bounded execution adapter and privileged uncertainty reconciliation,
generate per-deployment TSIG, restrict BIND grants, and replace all legacy writer
paths together. It must define the manual/CDS ordering and teaching trust policy
without bypassing the shared gate.

Run crash/recovery, distinct-UID and mount-namespace tests and a reversible DNS
acceptance in the dedicated LAB only after those pieces are integrated. Record
incremental deployment and recurring-worker costs. This sub-batch itself adds
no deployment invocation or package download; its suites remain maintenance
checks, not deployment overhead. Keep `nico` and its pending PR untouched.

## 11. Primary API references checked

- Python OS descriptor-relative file operations, `fsync`, `rename`, `replace`,
  directory descriptors and `scandir`:
  https://docs.python.org/3/library/os.html
- Python Unix file locking:
  https://docs.python.org/3/library/fcntl.html
- Apple archived `fsync(2)` description and limits of drive-cache persistence:
  https://developer.apple.com/library/archive/documentation/System/Conceptual/ManPages_iPhoneOS/man2/fsync.2.html

These references document primitives; they do not certify this application or
replace the unperformed runtime acceptance tests.

## 12. Continuity reconciliation and applicator v2

The 2026-12-16 continuity bundle contains an older operational checkpoint. Its
sections 1, 8 and 9 predate the recorded PHP 8.3 CLI result and the operator's
successful DS-1B.1 macOS application. Those completed steps must not be repeated.
The old section 9 also contains a truncated expected Git commit; the full base
commit in section 1 of this review remains the required value. The original
handoff is retained as historical evidence, not silently rewritten.

During this continuation, a fresh applicator fixture using the exact DS-1B.1
payload modes exposed a preflight defect in the recovered DS-1B.2 applicator:
it expected mode 0644 for `tests/ds/test-consumer-contract.py`, while the
operator-applied DS-1B.1 applicator installs that file as 0755. The old DS-1B.2
applicator would therefore reject the confirmed eight-file worktree. Earlier
fixture evidence did not catch this mismatch.

Use **applicator v2**. It corrects the expected mode to 0755 and updates this
review; it does not chmod or modify any preceding candidate file. The queue
module and queue test runner are byte-for-byte identical to the recovered
DS-1B.2 candidate. There are still only three new repository paths. Do not
change existing file permissions to satisfy the superseded applicator.

The two offline suites were re-executed in this continuation under Linux/Python
3.13.5 both as UID 0 and as UID 1000. Each run passed 54 queue tests/38 subcases
and 39 contract tests/131 subcases, with unchanged sources and no real DNS or
external process execution by the suites. This is not macOS, PHP-FPM, distinct-UID
producer/worker integration, or power-loss acceptance. Applicator-v2 fixture
results and their synthetic-baseline limitations are recorded separately in
the continuation evidence. No operator worktree, EC2, Git remote or AWS state
was accessed or changed.
