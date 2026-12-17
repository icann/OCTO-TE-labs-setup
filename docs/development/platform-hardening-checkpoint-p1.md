# PHP, DNSdist P1 and Cross-Workstream Continuity Checkpoint

**Status:** In Review

**Last Updated:** 2026-12-17

**Author:** Nicolas Antoniello (Git: 65007)

---

# Purpose and Evidence Boundary

This record closes documentary gaps between the August/September handbook and
DOC-DS-1. It records the committed PHP/nginx and DNSdist work preceding the
uncommitted DS candidate, plus adjacent workstream handoff boundaries. It is not
an installer, a new security advisory assessment, or authorization to publish.

Evidence precedence is: operator output for its named condition; source/review
for implementation intent; the 2026-12-16 master for explicitly identified
historical handoff statements. A test script's presence is not proof it ran.
This review did not query current GitHub, S3, AWS, Mac or EC2 state, run suites,
recheck package availability, or inspect another worktree. Record date is not
an inferred execution timestamp. Evidence keys E1-E6 are defined below.

# Branch and Publication Boundary

The DOC-DS-1 operator transcript confirms successful local application on the
same exact-state base: `nico-php-hardening`,
`aefcca91c0a95cd3e63a2ab741af6e059a838a5f`. The resulting thirty pending paths
comprise thirteen tracked modifications and seventeen untracked additions, with
no staging, commit or push. Eleven existing Markdown files were replaced and
one checkpoint added; the preceding eighteen candidate files were preserved.
Fifty Markdown files and 232 relative handbook links passed file-target checks.
Two pre-existing links to the root README were outside the supplied export and
were not revalidated. [E5]

This DOC-DS-2 follow-up changes thirteen existing Markdown documents and adds
this record. Its expected resulting scope is thirty-four pending paths:
sixteen tracked modifications and eighteen untracked additions. That state is
not demonstrated until the operator applies DOC-DS-2. No source, configuration,
test, original DS review or earlier DS checkpoint changes. Do not reapply older
functional applicators against the new documentation scope.

The historical master records this committed sequence before the DS work:

| Commit | Recorded purpose | Documentary interpretation |
|---|---|---|
| `ebc4c32` | PHP runtime and per-group nginx authorization hardening | Committed predecessor, not the new DS writer |
| `4d6bc7f1822fd3f8ff4d3aea24638edc5e22b453` | Bounded, fail-fast PHP HTTP checks | Precedes P0/P1; not a benchmark of total overhead |
| `8e7a0fc` | Portable platform/dependency policy P0 | Policy recorded; not full P2/P3 implementation |
| `aefcca91c0a95cd3e63a2ab741af6e059a838a5f` | Localized dnsdist source and persistent Lua startup | Present branch base; distinct from pending DS/docs changes |

Commit descriptions above are historical handoff/source records, not a fresh
remote-history query. Do not describe all hardening work as uncommitted: the
pending DS candidate and these committed predecessors have different states.
Conversely, do not infer that `main` or `nico` includes them. [E1, E2, E5]

# PHP and nginx Hardening

The master records an authorization bypass through a generic PHP location:
`/grp1/` required authentication while direct `/grp1/index.php` did not. The
hotfix scopes PHP execution to the generated group locations with authentication,
rejects unexpected PHP/PATH_INFO paths, validates the installed runtime and bounds
HTTP checks. The retained timeout artifact specifies a 3-second connection bound
and 10-second per-request bound with fail-fast behavior. These are limits, not
mandatory waits. [E1, E6]

The Type 2 baseline transcript provides direct runtime evidence: PHP 8.3 packages
at `8.3.6-0ubuntu0.24.04.14`, active/patched FPM according to the then-configured
validator, successful nginx syntax checks, unauthenticated group directory and
PHP responses of 401, valid group/labuser responses of 200, cross-group rejection
of 401, and invalid PHP/PATH_INFO responses of 404. The default-vhost index
returned 200. [E3]

These checks exercised the deployed predecessor. They do not certify the later
uninstalled DS JSON publisher through FPM or close TASK-0063. They also do not
close WebSSH authentication, bootstrap credential or identity-platform work.
Recorded package revisions and the old minimum are historical evidence, not an
assertion that they satisfy every present or future vulnerability requirement.

# DNSdist P1: Implemented Exception, Not Universal Platform Policy

P1 removes consumption of the three PowerDNS source/preference sets from shared
`hostX` preparation. Their old repository files remain; removal of their use is
not deletion of those files. The authenticated vendor exception is instead
localized to the dedicated dnsdist container. Its recorded validated selection
is Ubuntu 24.04 / Noble / amd64, dnsdist series 2.1, with observed package
`2.1.4-1pdns.ubuntu24.04`. This is not a permanent exact-version pin. [E2, E3]

The six implementation paths are:

```text
scripts/setup-containers.sh
scripts/lab-tools/dnsdist.sh
scripts/setup-lab.sh
scripts/dnsdist/install-package.sh
configs/dnsdist/package-source.env
configs/dnsdist/dnsdist.service.d/10-octo-te-lua.conf
```

The reviewed installer validates platform/source and the key fingerprint, uses
verified HTTPS and scoped APT signatures, bounds preparation, preserves existing
policy/timer state, and does not fall back silently to another source or series.
Only the added source is refreshed, preserving inherited distribution indexes;
that is not a guarantee that arbitrary stale templates can still install. [E2]

The service drop-in explicitly selects `/etc/dnsdist/dnsdist.conf` with `-C` for
both `ExecStartPre` and `ExecStart`. Startup/runtime checks precede public DNAT.
Provenance is retained at `/etc/octo-te/dnsdist-package-source.env` and
`/var/lib/octo-te/dnsdist-install-state.env`. Lua routing, addressing, ACLs,
parent-apex DS selectors and the existing 8-GB dnsdist ceiling were preserved.
P1 does not introduce a new service role, a platform-wide selector or Ubuntu
26.04 support. [E2]

# Evidence Matrix: Do Not Collapse Different Tests

| Condition | Result and evidence | Limit |
|---|---|---|
| Disposable dnsdist compatibility | Review records explicit-Lua compatibility and 220 routing queries across loopback IPv4/IPv6 and UDP/TCP [E2] | Review-reported maintenance matrix; not full deployment |
| Integrated P1 resume | Operator log reports install/persistent Lua PASS, exit codes 0/0, preserved inputs and stopped test container [E4] | That run explicitly did not test full deployment/public DNS/portal DS |
| Fresh Type 2 baseline | Operator log: Type 2, three groups, instructions NO; cloud-init complete; eight protected hashes OK; Lua listeners and PHP/nginx checks pass [E3] | Platform/runtime predecessor, not student DNS service or the new DS writer |
| Internal DNS | Operator log: eight SOA path checks and three paired group-DS comparisons; 14 read-only queries pass [E3] | NOERROR/NODATA baseline does not prove DS add/delete or validation chain |
| External DNS | Master reports seven checks passed from the Mac, AA/NOERROR, serial 6 and group DS NODATA [E1] | Historical handoff only here; raw external transcript not reopened |
| S3 publication | Master reports twelve P0/P1/PHP/Lua artifacts checked against the branch base [E1] | Historical publication, not a present remote hash or new release |

The internal log also found no named/nsd service in the inspected student
role containers. That is consistent with exercises not yet configured and
must not be misreported as successful student-zone service. The complete
parent delegation/DNSSEC chain and live DS writes remain separate gates. [E3]

Reported evidence locations (not downloaded remote backups):

```text
/root/dnsdist-p1-resume-run.MrRLvO/validation.log
/root/dnsdist-p1-resume.lr4g829b
/root/dnsdist-p1-type2-baseline.To5LPj.log
/root/type2-dns-baseline.0l48a1
/root/type2-dns-baseline-run.Qbqw7r/validation.log
~/Downloads/octo-te-type2-public-dns.rfhimdul
/tmp/octo-te-dnsdist-p1-publication.mt0OEk
```

# Timings and Remaining P1 Acceptance

The Type 2 baseline reports boot-to-cloud-init 823.860 seconds and UserData
805.184 seconds. The installer records refresh 3 seconds and installation
12 seconds, already included within the larger run. Do not add these nested
measurements or compare them causally with a different Type 1 profile. [E3]

P1 dependency/startup and the recorded platform-DNS baseline passed; the
original broad P1 acceptance list also required live portal DS add/delete and
cross-group authorization. That requirement remains open under BUG-0048 and
TASK-0063 through TASK-0067. P1 must not be labeled fully accepted end-to-end.
P2 centralization and P3 integrated reporting/freshness remain unimplemented
work in the [portability plan](platform-portability-plan.md). Source inventory
is not reproducible reconstruction and suite timing is not deployment cost.

# Adjacent Workstreams: Recorded Handoff, Not Imported Implementation

| Workstream | Last master-recorded state | What is not claimed here |
|---|---|---|
| Identity Foundation (`nico-auth`) | Foundation 1A isolated-role checks recorded; Foundation 1B software work partially tested; automated clean test last failed on an awk `index` variable | No final automatic PASS, authentication cutover, merge or review of current local bytes |
| Deployment reporting / ADR-0004 | Integrity versus advisory freshness and structured/summary reporting policy recorded | No completed reporting implementation; ADR-0003/0004 stay reserved and are not created/imported here |
| `nico` to `main` adoption | Master records PR awaiting human approval and deletion-protection confirmation after direct protected-branch push was refused | No current PR number/status, merge, branch deletion protection or S3 authorization verified |
| Main S3 preparation | Backup/inspection and publication precautions recorded | No present permissions guarantee, current backup verification or authorization to change access |
| Routing, scale, platform migration | Type 3/4 recovery, post-fix scale evidence and P2/P3 remain separate | No new routing acceptance, 200-group capacity or Ubuntu 26.04 support |

These are explicit E1 handoff boundaries. Keep all other worktrees and branches
untouched. Reopen their exact current source/evidence before modifying their
implementation or changing their acceptance status. Do not invent an ADR number
or reinterpret an old branch pointer as a current remote fact.

# Documentary Closure and Next Work

DOC-DS-1 local application is complete under TASK-0060; governance review remains
TASK-0026. This follow-up reconciles earlier PHP/P1 work and records boundaries
rather than making more runtime changes. Earlier five DS reviews, S-0001 through
S-0008, and the DS-1B.4 checkpoint remain historical and unchanged.

The next DS design task remains TASK-0062: durable enqueue acknowledgment and
bounded admission. FPM, promotion/rollback, execution containment, reconciliation,
TSIG/BIND/all-writer migration, manual/CDS ordering and comparable performance
measurements still precede activation. See the
[DS checkpoint](ds-hardening-checkpoint-ds1b4.md). No repeated successful tests,
metadata repair, repository cleanup or EC2 changes are needed for documentation.

A successful DOC-DS-2 application transcript can be retained externally; no
additional documentation-only batch is required merely to record its own
application. Future design changes will update their affected documents.

# Source Register

| Key | Source inspected for this reconciliation | Evidence class |
|---|---|---|
| E1 | `OCTO-TE-LABS-Master-Context-2026-12-16.md`, sections 2-7 in the supplied continuity bundle | Historical user-provided handoff, not current remote verification |
| E2 | `octo-te-dnsdist-p1-review-notes.md`, dated 2026-12-14 | Implementation review and explicitly classified preparation evidence |
| E3 | Operator `Pasted markdown(7).md` (Type 2 baseline) and `Pasted markdown(8).md` (internal DNS) | Terminal transcripts; no fresh remote read |
| E4 | Operator `Pasted markdown(5).md` (P1 resume) | Terminal transcript, with its stated exclusions |
| E5 | Supplied DOC-DS-1 application transcript and checksum-matched applicator/output snapshot | Current documentary input; thirty-path checkpoint |
| E6 | `apply-octo-te-php-http-timeouts.py`, retained historical artifact | Source bounds, not standalone execution evidence |

External evidence files are not copied into the repository by this batch. The
companion audit records archive/payload hashes and limitations. No credential,
TSIG literal, environment dump, current host assertion or external API claim
is added by this record.
