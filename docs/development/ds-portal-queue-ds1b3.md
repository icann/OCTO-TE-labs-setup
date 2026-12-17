# DS-1B.3 - PHP Producer and JSON Queue Interoperability

Author: Nicolas Antoniello (Git: 65007)

Date: 2026-12-16

Status: **In Review - offline integration candidate; do not deploy independently**

## 1. Accepted starting evidence

Continue on `nico-php-hardening`, base commit
`aefcca91c0a95cd3e63a2ab741af6e059a838a5f`. The operator's latest macOS
transcript confirms DS-1B.2 v2 applied, with eleven pending paths, no staging,
commit or push. Its SHA-256 is
`6fbea9215cc9640bab01be31c0b13c9afd136deac2023f3ff7e3d7b218626e32`.
Both the 39-test/131-subcase contract suite and 54-test/38-subcase queue suite
passed on Darwin/Python 3.9.6. Do not reapply the preceding batches.

Sources were reopened from the supplied DS-1A ZIP, the exact DS-1B.1 applicator,
and the exact DS-1B.2 v2 applicator. No Mac, EC2, GitHub or AWS access occurred.
Keep the historical reviews unchanged: this document records the new transport
without rewriting the earlier evidence or its acceptance limits.

## 2. Exact repository scope

| Path | Action |
|---|---|
| `configs/www/php/ds-portal.php` | Modify: use JSON publisher; consume and read back session token before publication |
| `configs/www/php/ds-json-queue.php` | Add: trusted context reader and single-link JSON publisher |
| `scripts/lab-tools/web.sh` | Modify: install the second shared helper once for Type 2, outside the document root |
| `tests/ds/test-portal-boundary.py` | Modify: retain the 68-case HTTP matrix, migrate legacy transport expectations |
| `tests/ds/portal_queue_fixture.py` | Add: shared private PHP CLI fixture, including optional distinct-UID Linux operation |
| `tests/ds/test-portal-queue.py` | Add: producer-to-parser/worker interoperability and failure cases |
| `docs/development/ds-portal-queue-ds1b3.md` | Add: this review and remaining acceptance |

There are three replacements of already-pending files and four additions.
Expected final worktree: **15 paths: two tracked modifications and thirteen
untracked additions**. Eight of the preceding eleven candidate paths remain
byte-for-byte unchanged, including the PHP page template, contract, queue worker,
and both Python core test suites. The preceding protected worker/cron/BIND/P1
manifest is checked too. Existing replacement-file modes are preserved; known
DS-1B.1/DS-1B.2 modes are checked, including the existing executable contract test.

No configuration/queue is created on the LAB, worker is activated, TSIG is
provisioned, BIND is changed, or DNS record is updated by applying this batch.
**Accidental standalone deployment would leave DS POSTs unavailable because
privileged runtime provisioning is not delivered. Do not deploy this candidate.**

## 3. Trusted context and proposed layout

The rendered group and domain remain the request authority. Neither a posted
owner nor Host/X-Forwarded-* headers may select a group, generation, path, key,
server or command. The existing nginx authentication remains required; this
batch does not prove or replace it.

The candidate reads a root-owned `0640` per-group file at
`/etc/octo-te/ds/portal/grpN.json`, with exactly these ordered fields:

```json
{"schema":1,"domain":"lab.example.test.","group":"grp1","generation":"11111111111111111111111111111111","producer_uid":33,"producer_gid":33}
```

The file must end with one LF and use this compact canonical JSON spelling.
The values above are synthetic examples, NOT deployment values: UID/GID and a
fresh generation must come from privileged provisioning. The canonical encoding
rejects duplicate keys and ambiguous alternate serializations. The domain is a
canonical trailing-dot name. The file group must match the configured producer
GID; the group/domain must match the rendered endpoint. Its maximum size is 4096
bytes. Regular-file type, single link, ownership/mode, opened inode, length and
observed metadata consistency are checked. This is not a cryptographic registry.

A context derives, rather than accepts from its JSON, the following paths:

```text
/var/lib/octo-te/ds/<generation>/channels/grpN/   root:producer-group 0750
  publish.lock                                root:producer-group 0660
  staging/                                    root:producer-group 0730
  inbox/                                      root:producer-group 0730
```

Ancestors must be root-owned real directories without group/other write access.
The two writable leaf directories must be distinct and on the same filesystem.
The privileged runtime adapter must bind these inboxes to the SAME group/domain,
generation and producer identity in DS-1B.2's independent private registry. This
batch does not create either side of that provisioning or retire generations.

The path layout is a new **In Review** integration proposal, not an assertion
about existing EC2 paths. The producer uses PHP path-based operations beneath
protected ancestors; it is not a descriptor-relative implementation. Root must
not replace directories/configuration during active publication. ACLs, mount
namespaces, local-filesystem semantics and FPM access need runtime acceptance.
A shared PHP UID remains a trusted producer across accessible channels; this is
not isolation against a compromised shared PHP process.

## 4. Publication protocol and boundedness

One pre-provisioned, root-owned publication lock per channel serializes
cooperating producers with nonblocking `flock`. It is never created, truncated
or removed by the web process. The worker's root-private writer lock remains
separate and unchanged. The worker never creates inbox names.

The producer generates a 128-bit random request ID, checks for collisions under
the producer lock (at most eight attempts), creates a private staging file with
exclusive creation and mode 0600, writes the complete bounded envelope, calls
`fflush` and file `fsync`, verifies metadata, and CLOSES the file before a
same-filesystem rename makes `<request-id>.json` visible in the inbox. No
hardlink is used; the consumer never needs to accept a transient link count of
two. Incomplete staging files are not in the worker's inbox.

PHP `rename()` is not a no-replace primitive. The lock, checked unpredictable
IDs and cooperating trusted-producer assumption prevent an existing name from
being overwritten in this protocol. This is not protection against another
process that has the same producer credentials and deliberately ignores the
lock. No cross-filesystem copy or legacy `/tmp` fallback is provided.

The envelope has exactly the seven DS-1B.1 fields, no group or writer command:
`schema`, `request_id`, `generation`, `created_at`, `operation`, `owner`, `ds_text`.
Deletion has empty `ds_text`; replacement contains the checked DS text. The
32-KiB envelope, 16-KiB DS text and 32-record limits remain. The Python consumer
independently validates the bytes, claimed ID and channel scope.

The new protocol bounds a single request, not total queue occupancy. Producer
quotas, per-group admission pressure, blocked-group reporting and safe stale-stage
cleanup remain mandatory runtime work. The web process cannot list the 0730
inbox, and is not given access to the worker's private receipts or recovery gate.
It can still enqueue new IDs while the worker has that group blocked. A queued
acknowledgment must not imply the worker will apply it.

## 5. Session consumption and result semantics

The POST is validated using the existing CSRF/context rules. Before any queue
side effect, a fresh token is saved, the session is closed and its in-memory
values discarded, then the same session is reopened and the token/context/time
are read back. The reopened session lock is held through publication. Cleanup
aborts that reopened session without rewriting already-verified values.

Checking only the boolean from `session_write_close()` is insufficient: PHP can
return true when a save handler fails. The candidate detects write warnings and
verifies read-after-write. Tests include an actual failing save handler and one
that reports success without writing. No request is published in either case.
This is a check of the trusted session handler, not power-loss durability or
protection against a malicious session handler fabricating its reads.

Valid requests consume their token even if subsequent publication fails. The
old token is never restored to enable an automatic replay. Invalid forms still
fail before queue publication. Cookie names, paths, Secure/HttpOnly/SameSite,
origin checks and per-group endpoint semantics remain unchanged.

`202` means queued, not applied in DNS, and includes the non-secret request ID.
A failure after rename is attempted is conservatively reported as uncertain,
with the ID and an instruction not to retry automatically. The producer never
removes an inbox file to pretend such an attempt did not happen. No raw records,
keys, session identifiers or tokens are logged by the producer.

**Durability limitation requiring resolution before runtime acceptance:** the
producer fsyncs the staged file but not its directory entry. The unchanged 0730
inbox contract provides no directory-read permission to the producer. Therefore
202 is NOT a guarantee that an unclaimed name survives a power loss. The worker
retains its own directory barriers while claiming and journaling. Stronger
pre-claim durable acknowledgment needs a separately reviewed permission/protocol
choice and crash tests; this batch neither weakens the worker's mode checks nor
silently claims that file fsync proves directory durability.

## 6. Tests and evidence

The refreshed portal boundary suite preserves all 68 preceding case intentions,
now checking JSON rather than `.DS`/`.DEL`. The new suite has 52 test methods and
18 parameter subcases: real PHP file publication, real Python contract/worker,
protected context, cross-group and generation rejection, exact-name replay,
uncertainty gates, malformed metadata, collisions, lock contention, partial
writes, sync/rename failure, closed-file/single-link publication and session
persistence failures. The executor is synthetic; the real DS compiler is used.

Local Linux/Python 3.13.5/PHP 8.4.24 CLI tests are recorded in the companion JSON.
The integration suite also runs with a root consumer and a real PHP child under
UID/GID 1000; these are local temporary fixtures, not PHP-FPM/nginx or EC2.
Non-root runs explicitly skip the one wrong-owner test that needs chown to a
different UID. Skips are reported, never counted as passes.

PHP CLI is an allowed external test process. Do not label this suite as starting
zero external processes. PHP network/shell/process APIs are disabled for fixture
execution, URL access is disabled, and open_basedir restricts file access to the
private tree. Python networking and consumer subprocess/DNS execution are blocked.
No package is installed, no HTTP listener opened, and no real DNS call made.

The earlier 39/131 and 54/38 suites are rerun unchanged for regression. Their
results still do not establish live TSIG/BIND/CDS or machine-crash acceptance.
The source-compatible Python 3.9 syntax check is not a claim that this new batch
has run under the operator's Python 3.9.6 before its supplied execution result.

## 7. Application and continuation

Use `apply-octo-te-ds-portal-queue-ds1b3.py` and its companion SHA-256. Run
`--check-only` before applying on the Mac, without sudo. The applicator checks
the exact branch/base, empty index, eleven-path scope, preceding hashes and known
modes. It backs up the three replaced files outside the worktree and adds four
files. It preserves existing replacement-file modes. Exact applied state is a
no-op; partial or unexpected state is rejected without repair.

Do not edit the worktree concurrently. Hash checks detect changes before/after
publication but cannot provide a filesystem compare-and-swap against an editor.
On failure, rollback only restores/removes files still matching this invocation's
output. Concurrent edits and Git index changes are not reset. Preserve the
recovery record if any rollback step reports a conflict.

The Mac does not need a PHP installation. With no PHP CLI, PHP lint and both PHP
suites are explicitly NOT RUN; Python regression, syntax, whitespace and the
bounded renderer-install fixture still run. `--require-php` makes absence fatal.
This optional skip is acceptable only for local candidate application, not full
acceptance. The offline tarball contains all required source/test files for a
subsequent private PHP 8.3 CLI test on the dedicated EC2, without installing the
candidate into the running portal. That new test remains to be run by the operator.

Remaining before activation: provisioning and registry coherence, session/FPM
permissions and identity, queue quotas, durable enqueue decision, execution
adapter/containment, uncertainty reconciliation, TSIG once per deployment,
exact-apex DS-only BIND grants, migration of ALL legacy writers and explicit
manual/CDS ordering. Keep `nico`, its PR, `main` and `nico-auth` unchanged.

The renderer adds one shared helper installation for Type 2, not a per-group
package or test invocation. No regression suite is put on the deployment path.
No deployment-time delta or performance improvement is claimed without a
comparable before/after measurement.

## 8. Primary API references checked

- PHP session close semantics: https://www.php.net/function.session-write-close
- PHP exclusive creation: https://www.php.net/manual/en/function.fopen.php
- PHP rename and overwrite semantics: https://www.php.net/manual/en/function.rename.php
- PHP advisory/nonblocking locks: https://www.php.net/manual/en/function.flock.php
- PHP file synchronization: https://www.php.net/manual/en/function.fsync.php
- PHP random bytes: https://www.php.net/manual/en/function.random-bytes.php
- Python 3.9 subprocess UID/GID options: https://docs.python.org/3.9/library/subprocess.html

These references document primitives, not certification of this candidate.
