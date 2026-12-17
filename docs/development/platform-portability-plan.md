# Platform Portability and Dependency Policy - Implementation Plan

**Status:** In Review

**Last Updated:** 2026-12-17

**Decision:** [ADR-0005](../decisions/ADR-0005-portable-platform-and-dependency-policy.md)

## 1. Original starting checkpoint - 2026-12-09

The operator-confirmed hotfix branch is `nico-php-hardening` at `4d6bc7f`.
The PHP hotfix and bounded HTTP checks were published and their candidate
behavior was tested. This plan must not modify the other `nico-auth` worktree
or its uncommitted Foundation 1B work.

The Type 2 test instance is preserved. Its shared `hostX` preparation failed
on unavailable PowerDNS repository metadata before the Type 2 DS tests.
Do not rerun the full deployment, erase the instance, or bypass APT signature
validation just to investigate the source failure.

## 1.1 Recorded progress through 2026-12-17

The starting checkpoint above is historical, not the next action. Later P0/P1
commits lead to `aefcca91c0a95cd3e63a2ab741af6e059a838a5f`; the original failed
Type 2 attempt was followed by successful P1 integration and a new three-group
Type 2 baseline. Do not rerun the failed deployment or assume its preserved
instance is the current test target. See the
[PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md) for source attribution,
versions, recorded checks and the separate uncommitted DS candidate.

| Stage | Recorded status | Remaining boundary |
|---|---|---|
| P0 | Policy documents present; master records commit `8e7a0fc` | ADR-0005 remains In Review; central consumers not implemented |
| P1 source/startup | Component exception implemented at the branch base; installation/persistent Lua and fresh Type 2 checks recorded | Not full live DS add/delete/cross-group acceptance |
| P2 | Planned | Central platform policy and consumers not delivered |
| P3 | Planned | Integrated reporting/freshness/timing not delivered |

## 2. Incremental batches

### P0 - Record policy (historical batch)

Files:

- `docs/decisions/ADR-0005-portable-platform-and-dependency-policy.md` (new)
- `docs/decisions/README.md` (index entry)
- `docs/development/platform-portability-plan.md` (new)
- `docs/reference/software-stack.md` (policy section and review boundary)

No installation, network, runtime, CloudFormation, package, or service change.
The platform-wide source-policy design remains documented, not implemented;
the later P1 exception is narrower. ADR-0003 and
ADR-0004 remain reserved for their existing identity workstream decisions;
this branch must not reuse their numbers.

### P1 - Resolve the necessary dnsdist dependency

The original investigation required the following evidence (retain this as
historical criteria, not a request to repeat completed checks):

- actual OS and architecture inside preserved `hostX`;
- cached APT candidates, origins, priorities, and available revisions;
- applicable Ubuntu and vendor advisories and obtainable security fixes;
- all source consumers in scripts, configs, and relevant workshop material.

Cached `apt-cache` output is discovery evidence, not proof that metadata is
fresh or that a candidate is secure. Check fresh authenticated metadata
before approving installation. A host's package candidate or subscription
status is not sufficient evidence for a container.

The 2026-12-09 policy review referenced USN-8037-1 for Noble dnsdist through
ESM Apps as a reason to check effective coverage. This is a historical reference,
not a refreshed or exhaustive security-advisory assessment in this update:
https://ubuntu.com/security/notices/USN-8037-1

If the Ubuntu source meets requirements, prefer it. Otherwise document a
minimal vendor-source exception with its rationale and compatibility evidence.
Do not select a source from a website's "stable" label alone and do not
assume that changing HTTP to HTTPS recreates missing repository metadata.

The likely code touchpoints to audit are `scripts/setup-containers.sh`,
`scripts/lab-tools/dnsdist.sh`, `configs/dnsdist/`, and `configs/apt/`.
This is an investigation list, not an approved patch-file list. Define the
exact implementation scope after examining the checkout.

P1 acceptance reconciliation (not an undifferentiated full PASS):

| Original criterion | Recorded result | Qualification |
|---|---|---|
| Preserve public dispatcher | Implemented and observed in Type 2 baseline | No replacement DNS product |
| Remove unnecessary shared sources | P1 stops consuming all three in `hostX` | Old source files remain in Git; source/lifecycle evidence is not fresh inventory of every host |
| Select authenticated source | Recorded vendor exception and installed revision | Historical review/transaction, not a current vulnerability or availability assessment |
| Validate generated Lua | Explicit configuration and packaged service tested | Lua preserved, not YAML migration |
| Routing/transports | 220-query isolated matrix recorded; internal 14-query baseline; external seven-check result in master | Different evidence scopes; no live DS-write acceptance inferred |
| Preserve PHP authorization | Type 2 baseline records expected 401/200/404 results and bounded validator | Predecessor, not new DS FPM integration |
| Type 2 DS add/delete and cross-group requests | Pending under BUG-0048 and TASK-0063 through TASK-0067 | Do not close P1 end-to-end acceptance |
| Timing | Measurements retained | No comparable before/after overhead or savings established |

The [PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md) identifies direct
transcripts versus review/handoff-only statements. Successful prior conditions
need not be repeated simply to continue documentation.

### P2 - Centralize platform and component exceptions

Implement one maintained platform policy and its consumers. Define the
physical file schema in this batch; do not add an unused configuration file
and call the migration complete.

Consumers include CloudFormation/AMI selection, container image selection,
source setup, runtime/service discovery, and validators. Generated cloud
artifacts must be checked against the policy used to publish them.

Inventory and migrate duplicated OS selectors, hardcoded PHP package/service
assumptions, Redis major checks, and vendor source selectors. Preserve
existing security requirements until their replacement is reviewed. Do not
rewrite every component merely to conform to a new framework.

P2 acceptance:

- [ ] One authoritative selection; no divergent hand-maintained copies.
- [ ] Host and container detection are independent and checked against policy.
- [ ] Vendor exceptions are small, justified, and removable.
- [ ] Unsupported combinations fail before destructive operations.
- [ ] No runtime discovery of a new release series or silent source fallback.
- [ ] Future Ubuntu migration changes policy first and code only as necessary.
- [ ] Current and proposed platforms have explicit test evidence, not assumed support.

### P3 - Reporting, freshness, and timing integration

Integrate with the reporting policy from ADR-0004 without importing unfinished
identity services. Preserve the distinction between required integrity/health
failures and unavailable advisory freshness checks.

Record policy revision, actual package revisions, sources, images, and
stage timings. Reuse already collected checks; do not rerun them to produce
the report. Keep the terminal summary short and the detail structured.

Recommendation text:

```text
Test available updates in a dedicated disposable VM before updating the selected sources or pinned versions.
```

The addition of "selected sources" covers distribution/vendor policy changes
as well as explicit artifact pins. This plan does not retroactively edit
ADR-0004 on another branch; reconcile that wording during the documentation
integration batch.

## 3. Recorded timing evidence

These are operator-supplied observations, not targets or general performance
guarantees. No additional benchmark was run to produce this document.

| Observation | Recorded elapsed time | Boundary / limitation |
|---|---:|---|
| Type 1, 3 groups, instructions disabled | 970.960 s | Boot to cloud-init final message; excludes pre-boot AWS work |
| Same run, sum of cloud-init stages | 961.956 s | Not the same boundary as elapsed boot time |
| Same run, user-data execution | 954.127 s | Does not separate our individual scripts |
| PHP/nginx validator repeat, before HTTP limits | 0.261 s | Single warm runtime sample |
| PHP/nginx validator repeat, bounded HTTP | 0.229 s | Single warm runtime sample; not proof of a speed improvement |
| Failed Type 2 attempt, user-data to failure | 332.164 s | Failure, not LAB readiness |
| Same failed attempt, final uptime | 350.670 s | Includes boot; not comparable to a successful ready state |
| Later successful Type 2 P1 baseline, 3 groups, instructions NO | 823.860 s | Boot to cloud-init; not comparable causally with Type 1 |
| Same Type 2 run, UserData | 805.184 s | Nested within boot-to-completion |
| Same Type 2 dnsdist source refresh / installation | 3 s / 12 s | Nested within the deployment, not additional elapsed time |

The later values are from the Type 2 baseline transcript recorded in the
[PHP/P1 checkpoint](platform-hardening-checkpoint-p1.md). They do not prove a
performance improvement or a bounded deployment delta.

The successful Type 1 run is dated 2026-12-08 in the supplied cloud-init log.
The repository failure is dated 2026-12-09. No equivalently configured
pre-hotfix benchmark is available to attribute total deployment overhead.

## 4. Execution and integration boundaries

Keep the PHP hotfix commits, P0 documentation, P1 source remediation, and P2
policy consumers separate. Do not merge unfinished Foundation 1B into stable
`nico` to solve this repository problem.

The original P0 batch targeted a then-clean worktree. It is not an instruction
to clean the current uncommitted DS/documentation work. DOC-DS-1 has now been
applied locally; DOC-DS-2 requires that exact thirty-path state and declares
its own transition to thirty-four. No applicator may stage, commit, push or
alter the neighboring worktree.

Only after P1 restores the necessary dependencies and Type 2 tests pass
should the completed release candidate proceed to stable integration.
That does not make future platform-policy work a prerequisite to ship an
otherwise validated security fix.

## 5. Reporting honesty

A policy document is not a working platform selector. A successful APT
candidate query is not security approval. A successful syntax check is not
proof of DS behavior. A recorded version is not a guarantee that its artifact
will remain downloadable. Keep these boundaries visible in the engineering
record and deployment report.
