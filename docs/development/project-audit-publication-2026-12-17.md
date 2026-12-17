# Project Capture Audit and Documentation Publication Boundary

**Status:** In Review

**Last Updated:** 2026-12-17

**Author:** Nicolas Antoniello (Git: 65007)

---

# Purpose and Decision

This record connects the captured project source, existing handbook, operator
acceptance evidence and publication mechanism. It is a static cross-check of a
specified snapshot, not a security certification, live installation approval,
complete review of all historical Git objects or proof of parity with every branch.

The recommended immediate publication is **Markdown only on
`nico-php-hardening`**. Keep the uncommitted DS runtime and test candidate local.
Do not publish that candidate to S3, merge it into `nico`/`main`, or execute it as
an integrated deployment. A documentation checkpoint does not approve either
unfinished DS functionality or the already tracked legacy security findings.

# 1. Captured Inputs and Integrity

The operator supplied `octo-te-project-review.zip` with SHA-256:

```text
9b7b16ac58355f849a4b7fa2eb0ebee25b7f669c3dec9044bceda602fc18c44a
```

The archive CRC and internal SHA-256 manifest were checked. The source manifest
has 150 paths: 135 copied unchanged, 12 redacted export copies and 3 omitted.
The exporter completed its local capture at `2026-12-17T22:49:49.622998Z` and
reported a second content/hash and Git-state comparison. That is not an atomic
filesystem snapshot or an independent remote read of the operator's Mac.

Captured worktree:

```text
Branch: nico-php-hardening
HEAD: aefcca91c0a95cd3e63a2ab741af6e059a838a5f
Pending paths: 34 (16 tracked modifications, 18 untracked additions)
Staged changes: none reported in the captured status
```

The separate successful DOC-DS-2 operator transcript agrees with that state.
Its logs remain under `~/Downloads/octo-te-doc-ds2-run.MvC41c/`; recovery records
are in the `octo-te-doc-ds2-backup._q5bbof4` subdirectory. Those remote bytes were
not downloaded again.

## Redactions and exclusions

Seven exact original files were recovered from earlier delivered artifacts only
when their SHA-256 matched the full-project export's `source_sha256`: four
handbook documents, `scripts/lab-tools/web.sh` and two PHP test fixtures. The
redacted export is never used as a replacement for an original file.

Five original texts remain partially hidden in this audit: `do-dns-lab.sh`, the
three legacy DS Perl writers and `lab-tools/passwords.sh`. Their visible code can
support bounded observations, not certification of the hidden values or full-byte
comparison. The omitted paths are:

- `configs/deploy-parameters.cfg`;
- `configs/ns1/nsupdate.key`;
- `configs/iborder-rtr/VPN_with_ISPs/wireguard/root/wg0.private`.

No omitted secret or private key was reconstructed. Redactions in a ZIP do not
remove anything from the worktree, existing Git history, a published branch or an
S3 artifact. Conversely, omission by a filename heuristic does not establish that
the file currently contains a live secret. New candidate runtime files are not
part of the proposed documentation commit.

# 2. Comparison with the Recorded Git Baseline

Git blob IDs were recomputed from exact available originals using the Git blob
header and compared with the captured `HEAD` tree inventory:

| Result | Paths | Meaning |
|---|---:|---|
| Exact match with captured HEAD blob | 108 | Available bytes match that baseline object ID. |
| Different from captured HEAD | 16 | Matches the tracked modification inventory; 14 documents and 2 runtime files. |
| Not in captured HEAD | 18 | Matches the new-file inventory: 7 documents and 11 runtime/test files. |
| Still redacted | 5 | Original byte equality was not tested here. |
| Omitted | 3 | Original contents were not read in this audit. |

This accounts for all 150 source paths. The comparison is content evidence, not
execution evidence or a claim that every source line has been formally verified.
The reviewed cross-cutting paths include CloudFormation/UserData, publication,
setup and orchestration, DNS routing and signing, web rendering/authentication,
legacy/new DS paths, instructions, routing/RPKI entrypoints, and their corresponding
handbook descriptions. Existing test reports remain separate; no DS suite was rerun.

## Public branch observation

The operator's anonymous `git ls-remote` capture finished at
`2026-12-17T22:49:50.572678Z` and reported:

| Public ref | Captured commit |
|---|---|
| `HEAD` / `main` | `5c9bd8a1bde60d02e6311e1f037a383a77b24748` |
| `nico` | `47881eebb69b238f7996eee68ae392195a028726` |
| `nico-php-hardening` | `aefcca91c0a95cd3e63a2ab741af6e059a838a5f` |
| `nico-auth` | `c80445d9a5c5c0363ee1068c1d14f5b286cf7269` |

The local hardening HEAD matches that observed public hardening ref. This is the
basis for comparing its working-tree changes, not a claim that the 34 pending
paths are already published. The older local `nico` branch ref was
`bd03449451f27f9de2cf6759155f1a3648ce9166`; do not confuse it with the observed
public `nico` tip or silently merge either one.

**Limitation:** attempts in this review to retrieve the exact other branch trees
through the available public web/API routes did not succeed. Container network
resolution also failed, and the GitHub connector is disabled by administration.
The public repository landing page was readable, but cached page content cannot
replace those pinned trees. There is no completed file-by-file comparison against
`main`, `nico` or `nico-auth`, and no current PR/ruleset/S3 inspection. TASK-0072
retains that work before any cross-branch merge or stable promotion. A direct
remote-ref check is required again immediately before any scoped push.

# 3. Findings and Documentation Treatment

| ID | Source and observation | Treatment / boundary |
|---|---|---|
| AUD-01 | Root `README.md` describes validated platform behavior and deployment steps without the current DS candidate boundary. | Add a dated warning and links; preserve historical baseline evidence. Do not label pending DS code as deployed. |
| AUD-02 | `.github/workflows/sync_to_s3.yml` has `on: push` with no branch/path filters, then renders and synchronizes the checked-out tree. | Document that even a docs push can publish all committed artifacts. Keep the workflow unchanged in this documentation batch. |
| AUD-03 | Type 2 `lab-tools/web.sh` installs the new PHP helpers; the new publisher requires protected per-group configuration. `setup-lab.sh` never calls `ds_provision.py` or the Python worker. `configure_cron` still installs all three legacy writers. | The local candidate is not fully inert if deployed: PHP can be selected while required provisioning/consumer migration is absent. Keep it out of the documentation commit and artifact publication. |
| AUD-04 | The workflow reads `vars.VPNPRIVATEKEY`, substitutes an artifact, uses a mutable `s3-sync-action@master` reference and `--follow-symlinks --delete`. | Record publication/secret-handling and release-control work in TASK-0071; no live secret value or S3 permissions were examined. |
| AUD-05 | `stop_all()` calls `stop_nginx` and `stop_webssh`; `start_all()` calls neither corresponding start function, in addition to using `start_student_servers`, absent from supplied modules. | Expand the existing BUG-0044 description and correct the lifecycle reference. This is source inspection, not a performed stop/start test. |
| AUD-06 | The active WebSSH vhost lacks nginx `auth_basic`, while nginx generation writes an unused WebSSH htpasswd file. Fixed bootstrap accounts and password logging also remain visible. | Already tracked by BUG-0040/0041 and TD-0040. Preserve their open status, avoid claiming the PHP group-page hotfix fixed WebSSH. |
| AUD-07 | Type 3 sets `StudentAuthServers`, while consumers use `StudentAuth`; Type 4 copies `RPKIfortX` although setup creates `fortX`; VPN DNAT/SG gaps remain. | Existing BUG-0020/0021/0022 and profile warnings already cover these issues. No routing recovery or new runtime result is asserted. |
| AUD-08 | `setup-containers.sh` no longer injects the old PowerDNS sources; dnsdist P1 has a scoped source and explicit Lua service override before public DNAT. | DOC-DS-2 already reflects this. Preserve P1 implementation/evidence and the remaining broad live-DS criterion. |
| AUD-09 | `IntegratedInstructions` selection, 3-64 group check, destructive `--deploy` ordering, fixed addressing, NAT64 cleanup and count methodology are already documented against the source. | Do not duplicate entries or close BUG-0042/0043/0045/0047 and scale tasks. The group count is not newly expanded by this audit. |
| AUD-10 | The new DS contract, publisher, queue and detached initializer are present; real FPM mapping, publication durability/admission, executor containment, reconciliation and coordinated TSIG/CDS migration are not complete. | Retain BUG-0048 and TASK-0062 through TASK-0067. Source presence and unit/CLI results are not operational acceptance. |
| AUD-11 | Root README and LICENSE are now in the capture. Earlier root-README relative links can now be checked. Export redactions affected four document copies. | Recover only checksum-matching originals and validate local file links with the root included. Do not write redaction markers into the handbook. |

No incidental runtime, permission, workflow, secret-rotation or configuration fix
is made to improve these findings. Such changes require their own engineering
scope and acceptance. The general dependency and lifecycle hardening backlog
remains substantive even after documentation is updated.

# 4. Publication Is Not Deployment

The checked workflow selects `DESTINATION_BUCKET` for `main` and
`DESTINATION_BUCKET-<branch>` otherwise. It excludes `.gitignore`, `.github/*`
and `.git/*`, not unfinished tests or runtime changes. The S3 action receives
AWS credentials through the secrets context and uses region `us-east-2` in the
captured file. No bucket region, policy or object contents were queried here.

An ordinary push can trigger that synchronization; no direct CloudFormation
invocation or existing-instance update appears in this workflow. The risk is
changing deployment artifacts for subsequent use, not proof that a push instantly
modifies a running EC2. A failed or skipped sync also means Git and S3 may differ.

## Scoped checkpoint selected for this cut

1. Apply the checksum-verified DOC-DS-3 Markdown changes locally first.
2. Verify the expected branch, unchanged runtime hashes, empty index and exact
   documentation publication allowlist. Reject unexpected edits; never stage `.`.
3. Re-read the target remote branch and require its tip to equal the reviewed base.
   No fetch/merge/rebase is needed to force a match; a different tip requires review.
4. Commit **only** the listed root/handbook Markdown changes with `[skip actions]`
   in the commit message; leave the thirteen source/test paths uncommitted.
5. Verify the new commit is a direct child of the expected base and contains only
   the expected documentation blobs. Then use an ordinary explicit-refspec push
   only to `refs/heads/nico-php-hardening`, without force or tags.
6. Confirm the remote ref and retain the resulting commit and command evidence.
   A timeout/rejection is not success; preserve the local commit, do not reset,
   automatically force, or amend an already published commit.

GitHub documents `[skip actions]` for `push` and `pull_request` workflows. It is
used here solely to separate a documentation snapshot from the captured S3
publisher, not to claim any security test passed or to bypass a repository rule.
Skipped required checks may remain pending and block a merge. It does not cover
`pull_request_target`, external webhooks or future non-skipped commits. Do not
open a PR or merge as an incidental part of this checkpoint.

Permanent review/release separation is TASK-0071. No workflow settings, rulesets
or organization automation are changed by the local publication helper. If local
hooks or repository policy require other steps, stop for review rather than
suppressing their controls.

# 5. Scope After Application and Commit

DOC-DS-3 changes ten existing Markdown files and adds this record. It preserves
the eighteen original DS paths, all historical DS reviews, both DS/P1 checkpoint
files and entries S-0001 through S-0009. No ADR is created or renumbered.

| Point | Expected local state |
|---|---|
| After DOC-DS-2 / captured input | 34 pending: 16 tracked modifications + 18 untracked additions |
| After DOC-DS-3 application | 38 pending: 19 tracked modifications + 19 untracked additions |
| After the proposed Markdown-only commit | 13 pending: 2 tracked runtime modifications + 11 new runtime/test paths |

The documentary publication contains 25 paths accumulated across these cuts,
not all 38 pending paths. It does not back up the unfinished source candidate.
Keep local source and recovery evidence; do not mistake a clean documentation
index for a clean whole worktree. The new commit invalidates prior applicators'
old-HEAD assumptions; record the actual new SHA for future batches. Do not rerun
an old applicator or reset HEAD to satisfy its preflight.

Applications/commits/pushes are not claimed until the operator supplies their
results. A future code publication requires a separate decision about incomplete
features, secrets, deployment automation and branch integration.

# 6. Acceptance and Remaining Work

This audit expands documentary coverage but does not establish:

- complete public cross-branch parity or the current state of another worktree;
- absence or revocation of secrets in omitted/redacted files, history or artifacts;
- current package security, a new deployment, real FPM requests or a DNS write;
- power-loss durability, occupancy control or exactly-once network effects;
- completed BUG-0048 remediation, routing restoration, Ubuntu migration or scale acceptance.

The next DS design remains TASK-0062 after this documentary checkpoint. Regression
suites are maintenance checks, not new steps in ordinary deployment. The review
adds no package, container, service, network test or deployment-time delay.

# 7. Source Register

- Operator `octo-te-project-review.zip`: source tree, manifest, repository-state,
  public-refs and redaction report; archive SHA above.
- Operator successful DOC-DS-2 application transcript in the conversation.
- Earlier DOC-DS-2 and DS-1B.4 bundles: exact matching originals only.
- Captured `.github/workflows/sync_to_s3.yml`, `lab-ec2.yaml`, root README,
  setup/lab-tools scripts, DS libraries/helpers/tests and their handbook counterparts.
- Existing [DS checkpoint](ds-hardening-checkpoint-ds1b4.md),
  [PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md) and historical reviews;
  prior evidence is retained within the scope recorded there.
- GitHub: [skip workflow instructions](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/skip-workflow-runs)
  and [workflow triggers](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows).
- Git: [commit](https://git-scm.com/docs/git-commit) and [push](https://git-scm.com/docs/git-push).

Public API documentation describes Git/GitHub behavior, not the unseen current
repository settings. The new source/publication review remains **In Review**.
