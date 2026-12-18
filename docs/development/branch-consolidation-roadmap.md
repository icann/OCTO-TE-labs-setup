# Branch Consolidation Roadmap

Author: Nicolas Antoniello (Git: 65007)

**Last Updated:** 2026-12-17

Record date: 2026-12-18 (America/Montevideo)

**Status:** In Review

**Maintainer direction:** Confirmed. Execution and acceptance gates remain subject to their own review. This document does not authorize a merge, deployment or branch deletion.

## 1. Purpose and maintainer intent

This roadmap connects the current hardening work back to the project's development objective instead of treating each branch as an independent permanent product.

The maintainer clarified in the current conversation that:

- `nico` is the working development baseline and eventual consolidation target, although the project originated from `main`.
- A promotion of the earlier `nico` baseline to `main` is awaiting another project member's approval. This is maintainer-reported governance state; its current PR number, head, approvals and rules have not been independently inspected for this document.
- `nico-auth` was created to develop centralized authentication and reduce repeated authentication while strengthening access boundaries.
- `nico-php-hardening` was created later in response to a critical PHP security issue, and its scope expanded to PHP/nginx, DNSdist and the DS update path. This document does not assign a CVE, independently date that issue, or certify the security of today's installed packages.
- The desired convergence is completed hardening into identity, completed integrated identity into `nico`, then continued development from `nico`.

**Agreed direction: finish `nico-php-hardening` -> integrate into `nico-auth` -> finish and validate the combined identity work -> consolidate into `nico`.** Promotion from `nico` to `main` remains a separately approved project operation.

This direction replaces any interpretation that the goal is to maintain three equivalent development branches or to copy one branch's tree over another. The maintainer confirmed this direction and requested its documentation. The technical gates below remain acceptance requirements, not claims of work already completed. [S1]

## 2. Evidence baseline and its limits

The supplied public capture identifies the following trees:

| Branch | Captured commit | Role in this plan |
|---|---|---|
| `main` | `5c9bd8a1bde60d02e6311e1f037a383a77b24748` | Institutionally maintained upstream; promotion requires project review. |
| `nico` | `47881eebb69b238f7996eee68ae392195a028726` | Development baseline and eventual consolidation target. |
| `nico-auth` | `c80445d9a5c5c0363ee1068c1d14f5b286cf7269` | Temporary identity/reporting integration branch. |
| `nico-php-hardening` | `fee5c49d3030a789f533cd0e604d83faa9e6b55a` | Active temporary hardening branch. |

Capture time: 2026-12-18T00:02:12.899691+00:00, which is 2026-12-17 21:02:12.899691 in Uruguay. These are snapshot identifiers, not fresh remote-tip assertions. The archive does not contain the original Git history database. Its Git ancestry observations and the independently checked tree comparison remain distinct evidence. [S2, S3]

The capture records `main` as an ancestor of `nico`. The specialist branches share the older `nico` baseline `bd03449451f27f9de2cf6759155f1a3648ce9166`; neither includes the captured current `nico` tip. Their sequential creation in time does not make the completed identity branch an ancestor of hardening. Therefore, a hardening-to-identity merge alone does not refresh identity against the current development baseline. [S2, S3]

The documentation-only commit `fee5c49...` contains the expected 25 Markdown changes and no runtime changes. The last operator transcript leaves thirteen runtime/test paths uncommitted in the hardening worktree. Those local originals must be preserved; a public branch capture is not their backup. No merge should be attempted in that dirty worktree. The Git manual specifically warns about restoring pre-merge state when nontrivial uncommitted changes exist. [S2, S3, W3]

The evidence supports completed scoped offline/detached checks through DS-1B.4, not complete DS runtime acceptance. Identity Foundation and its version manifest are published; centralized authentication, nginx cutover and the reporting interfaces are not demonstrated as fully implemented. [S2-S6]

## 3. Separate the pending promotion from future consolidation

There are two distinct deliveries to `main`:

1. **Existing delivery:** the earlier `nico` baseline already submitted for approval, according to the maintainer.
2. **Future delivery:** `nico` after reviewed hardening and identity consolidation.

Recommendation: keep the existing review bounded to its intended content. Record its actual base/head SHA, approval requirements and publication effects before acting; do not infer its reviewed head from a branch name. Avoid adding the future consolidation to the same head while it is being reviewed unless reviewers explicitly agree to broaden that delivery. New pushes affecting a PR diff can invalidate approvals under repository settings. [W1, W2]

Hardening and identity development need not wait for that approval. If it remains pending at the final `nico` integration gate, prefer resolving the baseline PR first. A separate fixed review branch or a deliberately broadened PR is an alternative only with maintainer/reviewer agreement; neither is created by this plan.

The intended result of promotion is the **reviewed file tree**, not necessarily the same commit SHA on both branches. Verify the actual resulting tree and protect any independently accepted changes to `main`. Do not reset or force-push `main` to make identifiers equal. [W3]

## 4. Global prerequisites

### 4.1 Source publication must be separate from artifact publication

The captured development workflows publish branch trees to S3 on unrestricted pushes. The previous `[skip actions]` documentation checkpoint is not a permanent release mechanism. Before the next substantive code push or integration push, settle TASK-0071: an explicit publication boundary, destination, immutable source reference, required validation/review and concurrency behavior. Keep validation running; do not use skip instructions to evade required checks. GitHub supports branch-limited triggers and protected environments, but the precise repository implementation still needs a reviewed change. [S2, S7, W4, W5]

Source commit, source push, S3 artifact synchronization and live LAB activation are four different events. No gate below authorizes all four merely because one passed. A push-triggered S3 sync is not proof that a running EC2 LAB has been redeployed.

### 4.2 Preserve work and traceability

Before any merge, protect the original local DS files, use a clean dedicated integration worktree, record all input SHA values, and obtain a recoverable checkpoint. Do not rely only on sanitized export copies. Review ordinary merges/PRs that retain both development histories; do not rewrite published history or resolve all overlaps by selecting one side wholesale. Any repository-specific linear-history requirement must be accommodated explicitly. [W2, W3]

### 4.3 Bound scope and testing

Finishing hardening is not synonymous with closing every item in the historical backlog. Required fixes that affect the accepted path must be completed. Other known issues retain explicit ownership and status; they are not silently accepted or marked fixed.

Regression suites remain maintenance/CI acceptance checks, not routine deployment steps. Reuse unchanged component evidence, but test changed interactions after merges and authentication cutover. A previous component PASS does not establish the merged system. Measure comparable before/after deployment and recurring costs; do not treat unittest timings as deployment performance.

## 5. Ordered execution roadmap

### Phase R0 - Establish the single plan and publication boundary

**Branches:** documentation-only alignment on hardening and identity, with the same roadmap bytes and path; no immediate merge or change to `nico`/`main`.

Record branch roles and the intended convergence. The pinned portion of `nico-php-hardening:TASK-0072` is complete with exclusions, and `nico-php-hardening:TASK-0073`'s prior documentation-publication goal is complete. Preserve dated audit records and add follow-up evidence rather than rewriting what was known then. Specify the controlled-push/publication behavior under TASK-0071 before code is published.

**Exit gate:** reviewed plan, bounded hardening and identity scopes, preserved local sources, protected pending-PR scope, and an explicit publication decision. This is not permission to activate DS.

### Phase R1 - Finish the current hardening scope

**Branch:** `nico-php-hardening`.

Keep the accepted PHP/nginx and DNSdist P1 evidence within its tested scope. Complete the DS path, including:

All TASK-0062 through TASK-0078 identifiers in this plan belong to the hardening backlog until R2 integrates it. Identity keeps its existing ADR-0003/0004 and FEAT-0041/0042 identifiers.

| Existing tracking | Required completion |
|---|---|
| TASK-0062 | Durable enqueue semantics, uncertainty windows, bounded occupancy/bytes, saturation, stale staging and blocked-group feedback. |
| TASK-0063 | Real nginx/PHP-FPM authorization/routing, sessions, identities, permissions and namespace tests using the candidate. |
| TASK-0064 | Installed configuration/registry/state lifecycle, safe promotion/rollback and controlled generation retirement. |
| TASK-0065 | Bounded real execution, child-process containment and privileged uncertainty reconciliation without erasing replay history. |
| TASK-0066 | Per-deployment TSIG, exact-apex DS-only BIND grants, coordinated replacement of all legacy writers and explicit manual/CDS ordering. |
| TASK-0067 | Integrated failure/crash recovery, reversible real DNS checks and comparable performance measurements. |

BUG-0048 closes only when its operational remediation is demonstrated. Resolve lifecycle defects such as BUG-0044 where they prevent the promised start/stop/restart/rollback behavior. This gate must not depend on SSO being implemented: test the hardening with the existing supported authentication boundary, then retest its interaction with SSO in Phase R3.

**Exit gate:** complete functional hardening for its declared supported profiles, reviewed sources committed with no secrets introduced, coordinated runtime acceptance, operational rollback instructions and an approved integration SHA. Offline DS libraries alone do not satisfy this gate.

**Scope outside this gate:** P2 platform-wide selection, P3 general reporting expansion, an Ubuntu release migration, additional routing capabilities or higher group limits are not automatically added to R1. A dependency necessary for safe acceptance remains a blocker; other work stays explicit in the backlog. The WebSSH centralized-access objective remains owned by R3, not falsely closed by the PHP hotfix.

### Phase R2 - Refresh and integrate into identity

**Target branch:** `nico-auth`.

Once the hardening input is ready and the relevant worktrees are clean, capture fresh target/source SHA values. Prefer the following reviewed integration order:

1. Incorporate the chosen current `nico` baseline into `nico-auth`.
2. Incorporate the accepted `nico-php-hardening` commit into that refreshed `nico-auth`.
3. Review both setup scripts, publication behavior and merged documentation; run the targeted integration regressions.

This refresh flows **from `nico` into the temporary branch**, not unfinished identity back into `nico`. If `nico` moves later, re-evaluate that delta before final acceptance. The exact commands and merge policy are deliberately not issued here. [S2, S3, W3]

Both specialist branches touch the setup scripts, decisions index, engineering log, backlog and todo. These are review touchpoints, not proven merge conflicts. Preserve the removal of old shared-template PowerDNS source injection while retaining identity Foundation lifecycle and network behavior. Resolve the branch-qualified S-0008 narratives with a documented mapping, not deletion of either record. [S2]

**Exit gate:** a reviewed combined tree containing the selected `nico` baseline, hardening and identity Foundation; no lost features; required integration checks passed. Retire hardening as an active development line after this gate, but retain its reference until final consolidation is confirmed. No remote branch or S3 resource is deleted automatically.

### Phase R3 - Complete unified identity and associated reporting

**Branch:** `nico-auth`, now incorporating the accepted hardening.

Finish the first delivery already described by ADR-0003. The captured ADR specifies one shared identity service, Authelia, two OAuth2 Proxy applications and Redis/SQLite state, with host-only application cookies. These are recorded In Review design choices, not fresh recommendations about component versions. Revalidate supported artifacts and security advisories when implementing the pinned baseline. [S4]

The first-delivery acceptance includes one normal credential entry per browser profile/deployment across the main site and WebSSH; `labuser` and per-group authorization; no cross-group HTTP/DS operation; no parent-domain application session cookie exposed to participant-controlled descendants; session persistence and expiry; fail-closed outages; explicit recovery/emergency access; and old-epoch rejection after wipe/redeploy or name reuse. Keep the existing ADR's browser and 3/30/60-group matrix unless an explicit reviewed change adjusts it. The ten-day session target is a policy to validate, not a demonstrated result. [S4]

The hardening consumer must continue to derive group scope from trusted configuration, not a posted owner or caller-selected group. Central login does not replace the consumer's independent authorization checks. Retest CSRF and session behavior under the new HTTP boundary rather than assuming the previous Basic-auth test transfers unchanged.

Carry ADR-0004 through this delivery rather than losing it during consolidation: pinned-artifact integrity, bounded advisory freshness checks, `deploy-platform.sh`, `lab-report`, `lab-version-check`, and safe text/JSON reporting on success and failure. Preserve the original fatal status; do not auto-upgrade or emit secrets. Reuse the hardening observations and timing data rather than creating a second reporting system or duplicate package scans. Any deliberate deferral of an ADR-0004 requirement must be documented and reviewed, not silently counted as complete. [S5]

**Exit gate:** end-to-end identity, authorization, recovery and declared reporting acceptance on the combined tree; no regression in PHP/DS/DNSdist; reviewed performance delta and operator instructions. Foundation plus `versions.env` is insufficient. External federation, HA and strict WebSSH target correlation remain separate scope unless explicitly elevated; their risk and exclusions must stay visible. [S4, S5]

### Phase R4 - Consolidate the accepted result into nico

**Target branch:** `nico`.

Resolve the existing `nico`-to-`main` review boundary first or obtain explicit agreement on its new scope. Reconcile any changes to `nico` since R2. Merge the accepted identity/hardening tree through the project's review mechanism. Verify that the resulting `nico` tree contains both workstreams and preserves independent baseline changes. [W1-W3]

Use a dedicated LAB to validate the resulting release candidate, source/artifact provenance, instructions modes where affected, authorization, lifecycle and performance for the declared supported profiles. Do not newly certify Types 3/4 or increased scale merely because this integration succeeds. The selected tests must target changed interactions and final acceptance, not blindly replay every historical preparation test.

**Exit gate:** `nico` is the reviewed integrated development baseline; relevant code and tests are committed; documentation describes that same tree; no feature remains available only in an abandoned local worktree. The institutional release to `main` is still a separate approval.

### Phase R5 - Retire temporary development lines

Confirm that all intended work from both specialist branches is integrated and all remaining work is explicitly transferred to the `nico` backlog. Preserve input/merge SHA values, acceptance evidence, historical narratives and recovery instructions. Stop new development on the temporary branches.

Delete branch references only after explicit review confirms nothing would be lost and project policy permits it. Check existing PRs, worktrees, users of branch-derived S3 paths and active stacks before separate cleanup. Retiring a Git branch does not authorize deleting its buckets, LABs or evidence.

**Exit gate:** `nico` is the sole active development baseline for the next project step. `main` remains the institutional upstream; this goal does not mean deleting it or banning future short-lived topic branches.

### Phase R6 - Promote the consolidated nico release to main

Propose the consolidated release through the required review after R4/R5, independently of the earlier baseline delivery. Verify current rules, approved tree, passing checks, artifact destination, release behavior and rollback. Obtain the other project member's approval where required. Do not bypass protections or reuse `[skip actions]` as a runtime release-control substitute. [W1, W2, W4]

**Exit gate:** the reviewed integrated content has been accepted into `main` and the intended publication results observed. Exact SHA equality between branches is not required by this roadmap; content/history semantics depend on the approved merge method.

## 6. Canonical document and branch-local tracking

This document is maintained at `docs/development/branch-consolidation-roadmap.md`.
DOC-CONV-1H and DOC-CONV-1A deliver identical bytes at that path in the two
specialist branches. They are synchronized copies of one policy, not independent
plans. During R2 retain one canonical path and reconcile any later edits explicitly;
carry it into `nico` at R4. Do not copy either whole handbook over the other.

The living roadmap, backlog, development index and immediate todo link this plan.
Current publication of this documentation is a separate operation from preparing
it: retain the operator's resulting commit SHAs and remote verification externally.
No success is presumed in a pre-publication document. `nico` and `main` receive no
new commit from this alignment, preserving the earlier promotion's review scope.

The source comparison is complete only for the four SHA values in section 2,
with the capture's omissions/redactions. The existing publication objective is
complete for `fee5c49d3030a789f533cd0e604d83faa9e6b55a`: 25 Markdown changes,
zero runtime paths. The Actions API returned no runs for that SHA at
`2026-12-18T00:02:02.768186+00:00`; this is not direct proof of unchanged S3.
No merge, PR approval, source-secret audit or runtime certification follows.

Identity's `configs/identity/versions.env` exists in published `c80445d...`.
The separate local Foundation 1B candidate described below contains an installer;
its review, corrections, installation acceptance, authentication activation and
ADR-0004 reporting remain pending. Do not recreate the manifest or describe the
local installer as absent. Preserve historical S-0008 wording as dated history.

Until R2, use `nico-auth:S-0008` for Identity Foundation and
`nico-php-hardening:S-0008` for DS Hardening. At R2, record a source-to-integrated
identifier table and update the affected references without dropping either entry.
No identifier is silently renumbered and no new ADR number is allocated here.
The identity follow-up uses DOC-CONV-1A rather than taking a numeric S-ID already
used by the hardening branch.

| Hardening tracking | Responsibility and exit evidence |
|---|---|
| TASK-0074 | R1 / hardening: accepted integration SHA after TASK-0062..0067 and required lifecycle/security fixes; never close from offline tests alone. |
| TASK-0075 | R2 / identity: refreshed `nico` baseline plus accepted hardening; setup scripts, workflow boundary and log mapping reviewed; integration tests passed. |
| TASK-0076 | R3 / identity: finish FEAT-0041/0042 and ADR-0003/0004; authorization, session, recovery and reporting evidence on the combined tree. |
| TASK-0077 | R4-R6 / maintainer: protect the existing promotion, integrate the accepted result into `nico`, retire temporary lines only after preservation checks, then obtain separate institutional approval. |
| TASK-0078 | R2 / documentation: resolve branch-qualified log IDs and preserve both narratives, links and decision history. |

Immediate order: continue local TASK-0062 design; resolve TASK-0071 before a
substantive source/integration push; complete R1 before R2. The present temporary
`[skip actions]` docs-only publication does not complete TASK-0071. Later R1 work
may expose required blockers; do not hide them or expand scope silently.

### Local Identity Foundation 1B candidate - 2026-12-18

The operator's separate `nico-auth` worktree capture finished at
`2026-12-18T12:05:05.836559+00:00`, on published base
`c80445d9a5c5c0363ee1068c1d14f5b286cf7269`, with an unchanged index and four
uncommitted source paths:

| Local status | Path | Observed candidate change |
|---|---|---|
| Modified | `configs/identity/versions.env` | Adds extracted-binary SHA-256 values to the existing version manifest. |
| Modified | `scripts/lab-tools/identity-platform.sh` | Adds software staging, installation and validation integration. |
| Modified | `scripts/setup-containers.sh` | Calls installation while identityX retains its bootstrap network and adds software validation. |
| Untracked | `scripts/identity/install-software.sh` | Contains the local Foundation 1B installer, bootstrap DNS and installation-state checks. |

These are **existing local candidate bytes, not a new implementation delivered by
this documentation batch**. The earlier public-tree comparison remains valid:
the installer was absent from the published tree, not from all local work.
Its presence does not demonstrate successful installation, authentication cutover
or reporting acceptance. Preserve the originals and their recorded hashes; do not
stash, reset, stage or publish them merely to make a documentation preflight pass.

A focused static check of the supplied installer found the previously reported
bootstrap-DNS AWK parser still using `index` as a loop variable at source lines
151-160. Running only that literal AWK program on a synthetic route line failed
with exit status 2 under the review environment's `awk`. Shell `bash -n` checks
passed, but do not parse the embedded AWK language. This is not execution of the
installer or a newly observed failure on EC2. Correction and tests of both the
existing-DNS and fallback-DNS paths belong to the later Foundation 1B functional
work; no automatic installation PASS is asserted. No runtime source is changed
by DOC-CONV-1 v2.

DOC-CONV-1 v2 preserves four identity candidate files and thirteen hardening
candidate files separately. Each documentation commit includes only its eight
Markdown paths. The respective remaining local scopes after publication are
four and thirteen, not clean worktrees. Neither docs-only push backs up those
uncommitted sources. The hardening-first R1/R2/R3 order is unchanged; a separate
critical mitigation would require explicit scope and review.

## 7. Completion criteria and non-goals

The consolidation milestone is complete when `nico` contains the accepted hardening and unified identity/reporting delivery, the handbook matches that implementation and acceptance evidence, temporary development lines have no exclusive unresolved work, and the next phase can start from that one baseline. A completed merge command alone is not sufficient.

This roadmap does not demand an empty global backlog, universal support for all LAB types, higher group limits, a new Ubuntu release, or formal proof of every old source line. Nor does it excuse unresolved security defects on the newly accepted path. Any known critical exposure on an active LAB needs a separately reviewed immediate mitigation; it must not wait for completion of the entire identity roadmap. No current active exposure is asserted here.

Preparing this roadmap does not execute a merge, commit, push, branch deletion, service change or deployment. Existing accepted evidence remains valid within its original scope. Package and Actions status beyond the supplied snapshot were not newly audited.

## 8. Sources and precedence

| ID | Source | Use and limitation |
|---|---|---|
| S1 | Maintainer's latest clarification in this conversation | Authority for project intent, branch roles and reported pending approval; not an independent current PR lookup. |
| S2 | `OCTO-TE-Public-Branches-Comparison-2026-12-17.md` and evidence register | Pinned cross-branch review, publication result, identity/hardening separation and documentation findings. |
| S3 | Supplied `octo-te-public-branches.zip`, `summary.json` and per-branch manifests | Exact captured tree identifiers and redacted source copies; archive SHA-256 recorded in the companion provenance file. |
| S4 | `branches/nico-auth/project/docs/decisions/ADR-0003-unified-lab-identity-and-access.md` in S3 | Captured identity design, requirements, exclusions and acceptance matrix; In Review and partially redacted. |
| S5 | `branches/nico-auth/project/docs/decisions/ADR-0004-deployment-reporting-and-software-freshness.md` in S3 | Captured reporting scope and validation; In Review, not implemented merely by publication. |
| S6 | `branches/nico-php-hardening/project/docs/development/engineering-backlog.md` and DS checkpoint in S3 | Existing task IDs, incomplete operational DS acceptance and validated earlier scope. |
| S7 | `.github/workflows/sync_to_s3.yml` in the captured hardening tree | Observed push-to-S3 behavior; not a live Actions/ruleset/S3 audit. |

Additional v2 source: operator-supplied local identity archive
`octo-te-project-review(1).zip`, SHA-256
`f506923f14a416c72d9a8670d9aa27ec11e0fe548e0ea7ec0804e7d3eb3c77de`.
Its four changed source files are available without redaction; the full export
still has declared redactions and omissions. The captured worktree is not a new
remote observation or runtime acceptance.

Primary API/governance references consulted for this plan:

- W1: GitHub Docs, Pull requests: https://docs.github.com/en/pull-requests/reference/pull-requests
- W2: GitHub Docs, About protected branches: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches
- W3: Git manual, git-merge: https://git-scm.com/docs/git-merge
- W4: GitHub Docs, Skipping workflow runs: https://docs.github.com/en/actions/how-tos/manage-workflow-runs/skip-workflow-runs
- W5: GitHub Docs, Deploying with GitHub Actions: https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/control-deployments

Public API descriptions explain mechanisms; they do not establish the current configuration or approvals of this particular repository. A failed retrieval of another GitHub documentation URL was not used as evidence.
