# DS-1A - Manual DS Portal Request Boundary

Author: Nicolas Antoniello (Git: 65007)
Date: 2026-12-14
Status: **In Review - partial candidate; do not deploy or promote independently**

## 1. Baseline and objective

Baseline: `nico-php-hardening`, commit `aefcca91c0a95cd3e63a2ab741af6e059a838a5f`.
The exact PHP template and renderer were reopened from the supplied nine-file
archive, SHA-256 `648fd9d09167a2685347b51892c42df7f29ab60b1f9bdcd1dd86f38843e9ff62`.

This batch implements the first boundary in the DS correction: untrusted HTTP
form values must not select a DNS owner outside the rendered group's exact apex.
It is not the complete DS security remediation. The queue consumers, TSIG and
CDS require a coordinated follow-up batch before deployment or acceptance.

## 2. Exact file scope

| File | Change |
|---|---|
| `configs/www/var/www/html/index.php` | Run validation before output; include a CSRF token in both forms; truthful response messages |
| `configs/www/php/ds-portal.php` | New shared request validation, session handling and transitional queue producer |
| `scripts/lab-tools/web.sh` | Install that helper once for Type 2, outside the document root, owned by root |
| `tests/ds/test-portal-boundary.py` | New offline PHP CLI regression runner |
| `docs/development/ds-portal-boundary-ds1a.md` | This implementation and acceptance record |

The rendered topology, credential generation, nginx authentication, cron,
workers, dnsdist, package sources, BIND configuration and Git branches are not
changed by this batch. The library is installed once per LAB, not once per group.

## 3. Endpoint authority

The group and LAB domain are rendered by `web.sh` into each PHP page. They are
not taken from a hidden field, URL query parameter, HTTP Host or arbitrary posted
owner. `grp1` can request changes only for `grp1.<DOMAIN>.`, including when the
page is accessed by `labuser`. Another group's name, a descendant, a lookalike
suffix or mixed-owner RRset is rejected before any queue publication.

This deliberately continues to rely on the already configured nginx endpoint
authentication. It does not add a second authentication system, change the
htpasswd files, or trust a client-provided user header. The offline tests do not
prove nginx/FPM authentication. They prove the application scope after the
request has reached a rendered endpoint. Trusted requester context through the
consumer will be implemented with the dedicated queue in DS-1B.

## 4. Accepted syntax and explicit limits

- One `owner [TTL] IN DS key-tag algorithm digest-type hex-digest` record per line.
- All owners must equal the server-derived group apex. Case and one final dot are
  normalized. Only ASCII LDH labels are accepted (IDNs require A-labels).
- Blank lines and semicolon comments are accepted; malformed non-comment lines
  reject the whole request rather than being skipped.
- Multiple DS records for one owner are accepted; exact canonical duplicates are
  coalesced. The historical output TTL remains 30; an input TTL is range-checked.
- Key tag: 0..65535. Algorithm: 1..255 (syntactic range, not a recommendation).
- Digest formats 1, 2, 3, 4, 5 and 6 are length-checked in one table; hexadecimal
  text is mandatory. Types 1 and 3 are retained only as historical teaching
  syntax, not endorsed for new secure delegations. This change does not silently
  introduce an unrelated cryptographic policy into an authorization fix.
- At most 32 input records, 16 KiB of decoded record text, 64 KiB request body;
  these are application limits, not substitutes for nginx/FPM body limits.
- Exactly one operation, scalar field values, URL-encoded content, no uploads,
  and no unexpected form fields. Type 1/3/4 POSTs return 405 rather than doing DS work.

This is syntax/scope validation, not proof that a DS matches a child DNSKEY,
that the child is signed correctly, or that the chain of trust validates.

## 5. CSRF and session behavior

A 256-bit random synchronizer token is stored in the server-side PHP session,
bound to a group context, compared using `hash_equals`, and expires after 1800
seconds. Each group uses its own cookie name/path. Cookies use Secure, HttpOnly
and SameSite=Strict; strict session IDs and cookie-only sessions are requested.
A successfully queued operation rotates the token so the old POST is not
accepted again under normal successful session persistence.

Explicit cross-site Fetch Metadata and inconsistent Origin/Referer values are
rejected as defense in depth. Token validation remains mandatory when these
headers are absent. Incoming Host/X-Forwarded-* values are not used to determine
the permitted origin. No token, session identifier, password or posted RRset is
written to logs by this code.

## 6. Queue compatibility is transitional, not a security acceptance

The producer still publishes canonical `.DS` and `.DEL` files in the legacy
`/tmp` queue. It checks file placement, permissions and complete writes, and
publishes using a no-clobber hard link only after content is complete. The
unsuffixed temporary file is removed. The delete payload deliberately has no
newline: the legacy consumer reads the first line without chomping it.

**This does not fix the consumer trust boundary.** Existing workers can still
accept forged local queue files, lack group/requester validation and adequate
states/locking, and contain the previously reported static TSIG material. FPM
PrivateTmp visibility and the actual worker filesystem view remain untested.
The legacy CDS writer remains another path requiring correction.

A 202 response means "accepted for processing", never "applied in DNS". Queue
publication failure returns 503. Session persistence failure is reported as an
uncertain submission state; callers must not retry automatically. Independent
of these messages, legacy `.done` files are NOT treated as a success guarantee.

Do not deploy this batch alone, submit live DS changes or advertise tenant-level
DS acceptance until DS-1B has replaced the queue/consumer boundary and the TSIG/
CDS paths, with an explicit teaching-mode CDS trust policy. The direct worker
path is not made safe merely by changing its PHP producer.

## 7. Offline validation

The delivered regression runner uses PHP CLI on a private copy of the helper
and template. Only the queue directory and absolute library include path are
relocated. Sessions and queue files are temporary fixtures; no HTTP listener,
real `dig`, `nsupdate`, DNS query, package installation or EC2 operation is run.

The initial local execution passed 68 assertions using PHP 8.4.24 CLI and Python
3.13.5: same-owner operations; cross-group and mixed-owner rejection; malformed,
missing, array and oversized input; numeric/digest limits; CSRF expiry, mismatch,
replay and cross-group separation; cookie parameters; checked publication
failure; actual rendered Type 1/2/3/4 entrypoints.

This is not a PHP 8.3 FPM integration run. On a test machine with PHP CLI:

```bash
python3 tests/ds/test-portal-boundary.py . --output /tmp/ds1a-test-results.json
```

The runner refuses to overwrite its output file. Python assertions must remain
enabled. No PHP installation is required on the Mac merely to apply the batch;
PHP lint there is optional and its absence must not be reported as a local pass.

## 8. Acceptance remaining

1. Review/apply this five-file candidate locally, without push or deployment.
2. Replace the queue/consumer contract and revalidate the same authorization
   rules in the trusted writer; add clear states, locking and bounded execution.
3. Generate per-deployment TSIG, constrain BIND grants, migrate every writer,
   remove literal secrets and use a protected key file.
4. Make CDS behavior/trust explicit and coordinate manual/CDS changes.
5. Test the combined candidate using PHP 8.3 FPM, existing nginx authentication,
   filesystem permissions/namespace, failure recovery, then a reversible DNS
   operation in the dedicated LAB. Retain the already passed dnsdist evidence.
6. Record the combined deployment cost. This patch adds one file installation,
   no package download, no new container, and no deployment-time regression suite.

`nico` and its pending PR to `main` remain unchanged. Keep implementation work in
`nico-php-hardening`. No production test is added to the ordinary deployment.

## 9. Primary references

- PHP session cookie parameters: https://www.php.net/manual/en/function.session-set-cookie-params.php
- PHP session security settings: https://www.php.net/manual/en/session.security.ini.php
- PHP constant-time comparison: https://www.php.net/manual/en/function.hash-equals.php
- PHP temporary-file fallback behavior: https://www.php.net/manual/en/function.tempnam.php
- OWASP CSRF prevention: https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html
- IANA DS digest registry (syntax assignments versus use recommendations): https://www.iana.org/assignments/ds-rr-types/
