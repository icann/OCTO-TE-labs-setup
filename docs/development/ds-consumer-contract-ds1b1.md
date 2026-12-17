# DS-1B.1 - Consumer Contract and Update Execution Core

Author: Nicolas Antoniello (Git: 65007)

Status: **In Review - inactive implementation building block; not a complete DS remediation**

## 1. Checkpoint and preceding acceptance

Base commit: `aefcca91c0a95cd3e63a2ab741af6e059a838a5f` on `nico-php-hardening`.
The five DS-1A candidate files must already be present, unchanged and uncommitted.
This sub-batch adds three files and does not change those five files.

The operator's DS-1A run on `dnsdist-p1-type2` passed 68 cases with PHP 8.3.6 CLI.
Both the runner and its log writer returned zero, and the three packaged source
hashes matched before and after. No candidate was installed in the live portal.

Evidence retained on that EC2:

```text
/root/ds1a-offline-php83.eg97B6/results.json
/root/ds1a-offline-php83.eg97B6/validation.log
```

This records a PHP CLI acceptance result, not PHP-FPM/nginx or worker acceptance.
The existing dnsdist and public DNS evidence does not need to be repeated here.

## 2. Exact sub-batch scope

| Path | Action | Purpose |
|---|---|---|
| `scripts/dsautomation/ds_contract.py` | Add | Independent validation, bounded file reading, CDS parsing, DS-only update compiler, execution outcomes and a pure state table |
| `tests/ds/test-consumer-contract.py` | Add | Offline standard-library tests; external processes and sockets are blocked |
| `docs/development/ds-consumer-contract-ds1b1.md` | Add | Scope, trust assumptions, contract and remaining integration work |

The new module has no live command-line consumer. Invoking it as a script exits
without processing files or sending updates. Neither cron nor the deployment
imports it yet. It does not scan `/tmp`, replace legacy workers, install a key,
change BIND, create a service or modify the PHP queue producer.

The existing production vulnerabilities therefore remain until the coordinated
DS-1B integration and acceptance are complete. Do not deploy DS-1A or this
sub-batch independently. Do not classify the whole DS feature as accepted.

## 3. Trust boundary - mandatory integration preconditions

`Scope(domain, group, generation)` must come from trusted runtime configuration
and an authenticated/privileged queue-channel mapping. It must NEVER be derived
from a submitted `group`, `owner`, file content or HTTP header.

The consumer derives the permitted apex from that independent scope, then checks
both the envelope owner and every DS record against it. A group field in JSON is
rejected, not used as authority. The claimed queue filename supplies the expected
request ID independently of the JSON body. The generation binds requests to the
active deployment; it is not a cryptographic identity or an authentication token.

**No HTTP identity is established by this library.** The portal/nginx boundary
remains a separate control. A future shared-PHP-UID queue must explicitly treat
the PHP producer as trusted; filesystem paths or JSON labels alone cannot claim
isolation against compromise of that shared web process. Stronger process
isolation would be a separate architectural decision.

Before `read_private_file`, the integration must atomically claim the request
into a directory not writable by the web producer, validate trusted parent
paths, and hold the shared writer lock. The file reader checks the final path
component with `O_NOFOLLOW`, regular-file type, one link, exact expected owner,
mode 0600, byte bound and observed mutation. These checks do not authenticate
arbitrary parent directories or promise atomic reads against a malicious process
holding an already-open writable descriptor. Only fully parsed in-memory bytes
are subsequently compiled; the raw pathname is not passed to `nsupdate`.

## 4. Structured request contract, version 1

A request has exactly these fields:

| Field | Contract |
|---|---|
| `schema` | Integer 1; a boolean, string or float is not accepted |
| `request_id` | Lowercase 32-digit hex, identical to the independently claimed ID |
| `generation` | Identical to the trusted deployment generation |
| `created_at` | Integer timestamp; at most 1800 seconds old or 60 seconds ahead |
| `operation` | `replace` or `delete` |
| `owner` | Exact authorized apex, after ASCII LDH normalization |
| `ds_text` | DS text for replacement; the empty string for deletion |

No requester-selected group, server, key path, TTL, execution command, actor or
CDS source field is accepted. Duplicate JSON keys and unknown fields are errors.
The outer document is bounded to 32 KiB; decoded DS text to 16 KiB and 32 input
records. Rejection is all-or-nothing, with fixed diagnostic codes rather than
logging submitted content.

The DS grammar independently follows DS-1A: owner, optional decimal TTL, IN DS,
key tag, algorithm, digest type and hexadecimal digest. Multiple owners, an apex
lookalike or a descendant are rejected. Duplicates are coalesced; output TTL is
30. Digest lengths for types 1 through 6 match the DS-1A teaching syntax table.

This deliberately is **syntax compatibility, not cryptographic approval**.
Historical digest formats are not recommended for new secure delegations merely
because a training parser can represent them. No DNSKEY matching, signature
validation or complete DNSSEC chain checking is performed.

## 5. CDS parsing is explicit teaching-mode parsing

The parser accepts only an explicit `mode='teaching'` selected by trusted code.
It does not implement a `validated` mode. No scheduled policy is activated by
this sub-batch, and the existing CDS exercise is not silently disabled.

Before returning a decision, it requires a successful query process, one QUERY /
NOERROR header, QR and AA, no TC flag, matching answer counts, and exact apex/IN
records. CNAMEs, wrong-owner answers, malformed RDATA, mixed delete signals and
failed commands with plausible stdout are rejected. An RRSIG is not evidence
of validation and is never used to claim authenticity.

An authoritative empty CDS answer means **no action**, not DS deletion. A single
`CDS 0 0 0 0` signal (or a text tool's `00` spelling of the zero payload octet)
produces a deletion decision; it is never compiled into a DS record. It cannot
be mixed with another record. This is signal parsing, not authorization to honor
it without the teaching trust decision and coordinated writer integration.

The final coordinator must serialize manual and CDS changes, specify what a
manual delete means while a child continues advertising CDS, and bound polling.
This module does not select that operational policy or poll any zone.

## 6. Update compilation, key-file API and result semantics

The compiler builds one DS-only transaction for one authorized group apex in
the configured parent zone. It never concatenates untrusted text into a shell
command. A replacement contains one delete followed by all validated additions
and one `send`; a deletion has no additions.

The execution API uses an argument array with `nsupdate -v -k <keyfile> -t ...`.
The key file is checked for size, regular-file type, ownership, one link and mode
0600. The body is not put in argv, logs or the update stream. The trusted adapter
must protect its directory and provision a valid key; the core does not parse,
generate, install or rotate TSIG material. Test fixtures contain no real key.

The default subprocess limit is 10 seconds with an inner nsupdate limit of 9
seconds. It never retries automatically. Like other OS process APIs, process
creation itself may not be interruptible at an exact deadline. No elapsed-time
claim is made from a mocked timeout test.

| Outcome | Meaning |
|---|---|
| `APPLIED` | `nsupdate` returned zero; server acceptance according to that process, not an independent public-DNS proof |
| `FAILED` | The process could not be started; no successful submission is claimed |
| `UNCERTAIN` | A started process timed out, was killed, or returned nonzero; do not infer unchanged DNS and do not retry blindly |

The state table permits PENDING to REJECTED or PROCESSING. Only PROCESSING can
become APPLIED after confirmed success. Recovering interrupted PROCESSING gives
UNCERTAIN, not a retry. Terminal states cannot transition back to PROCESSING.

**This is a pure state table, not a durable journal or exactly-once system.** The
integrating worker must persist PROCESSING before submission, persist its result
atomically afterward, handle journal write failure conservatively, and recover
crash leftovers without resubmitting uncertain updates. The semantic fingerprint
is a deduplication aid, not a MAC, signer identity or replay store.

## 7. Offline validation and operation

The delivered runner currently has 39 test methods and 131 parameter subcases.
It covers own/cross-group input; mixed owners; strict schema; generations and
request IDs; malformed DS; bounded/private files, symlinks, hardlinks and FIFO;
CDS status/flags/owners/deletion; update command construction; key-file checks;
simulated process errors/timeouts; and allowed/forbidden state transitions.

`subprocess.Popen` and socket creation are blocked throughout the offline suite.
The executor-specific tests mock `subprocess.run`. No real `nsupdate`, BIND,
network client, package installation, queue daemon or service is started.

Run from the repository on the Mac with existing Python 3.9 or later:

```bash
python3 -B tests/ds/test-consumer-contract.py . --output /path/to/a/new/result.json
```

The output path must not already exist. The suite uses private temporary files,
does not create bytecode in the repository, and checks that the module is
unchanged. No PHP installation on the Mac is needed. The fixture strings are
synthetic syntax test values, not DS records to publish in a live zone.

These tests are not equivalent to a trusted queue-origin proof, an actual
nsupdate/BIND transaction, an FPM session test or a durability/concurrency test.

## 8. Next coordinated DS-1B integration (not implemented here)

1. Provision a dedicated persistent queue and root-owned registry, with an
   independently trusted group channel and correct FPM/worker filesystem access.
2. Adapt the DS-1A producer to the versioned envelope and verify that nginx/FPM
   preserves the server-derived group context and existing authorization.
3. Implement exclusive claiming, a shared manual/CDS lock, durable results,
   deduplication, bounded batches, crash recovery and retention. No `/tmp` import.
4. Generate a key once per deployment, use protected key files in every writer,
   narrow BIND grants to exact group apices and type DS, and retire static key
   use. Key generation must not recur on every service start or request.
5. Replace the three legacy cron writer paths together; retain an explicit
   instructional CDS trust policy and defined manual/CDS ordering semantics.
6. Test failure recovery, real PHP 8.3 FPM/nginx and filesystem permissions before
   a reversible DNS operation in the dedicated LAB. Record incremental timing.

No new VM, dependency, service or deployment step is added by this sub-batch.
The regression suites remain maintenance tests, not per-deployment overhead.
Keep `nico` and its pending PR unchanged; continue on `nico-php-hardening`.

## 9. Primary references

- BIND nsupdate options and key-file guidance:
  https://bind9.readthedocs.io/en/stable/manpages.html#nsupdate-dynamic-dns-update-utility
- BIND exact-name update policy:
  https://bind9.readthedocs.io/en/stable/reference.html#dynamic-update-policies
- CDS acceptance and trust requirements:
  https://www.rfc-editor.org/rfc/rfc7344.html
- CDS delete signal:
  https://www.rfc-editor.org/rfc/rfc8078.html#section-4
- DS digest registry (syntax and recommendations are distinct):
  https://www.iana.org/assignments/ds-rr-types/
- Python subprocess semantics:
  https://docs.python.org/3/library/subprocess.html
