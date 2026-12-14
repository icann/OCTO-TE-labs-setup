# Platform Portability and Dependency Policy - Implementation Plan

**Status:** In Review

**Last Updated:** 2026-12-09

**Decision:** [ADR-0005](../decisions/ADR-0005-portable-platform-and-dependency-policy.md)

## 1. Starting checkpoint

The operator-confirmed hotfix branch is `nico-php-hardening` at `4d6bc7f`.
The PHP hotfix and bounded HTTP checks were published and their candidate
behavior was tested. This plan must not modify the other `nico-auth` worktree
or its uncommitted Foundation 1B work.

The Type 2 test instance is preserved. Its shared `hostX` preparation failed
on unavailable PowerDNS repository metadata before the Type 2 DS tests.
Do not rerun the full deployment, erase the instance, or bypass APT signature
validation just to investigate the source failure.

## 2. Incremental batches

### P0 - Record policy (this batch)

Files:

- `docs/decisions/ADR-0005-portable-platform-and-dependency-policy.md` (new)
- `docs/decisions/README.md` (index entry)
- `docs/development/platform-portability-plan.md` (new)
- `docs/reference/software-stack.md` (policy section and review boundary)

No installation, network, runtime, CloudFormation, package, or service change.
The source-policy design is documented, not implemented. ADR-0003 and
ADR-0004 remain reserved for their existing identity workstream decisions;
this branch must not reuse their numbers.

### P1 - Resolve the necessary dnsdist dependency

First obtain local evidence without editing sources or installing packages:

- actual OS and architecture inside preserved `hostX`;
- cached APT candidates, origins, priorities, and available revisions;
- applicable Ubuntu and vendor advisories and obtainable security fixes;
- all source consumers in scripts, configs, and relevant workshop material.

Cached `apt-cache` output is discovery evidence, not proof that metadata is
fresh or that a candidate is secure. Check fresh authenticated metadata
before approving installation. A host's package candidate or subscription
status is not sufficient evidence for a container.

USN-8037-1 lists a Noble dnsdist fix through ESM Apps. This is one concrete
reason to check effective coverage rather than automatically installing the
base Noble package; it is not an exhaustive list of current advisories:
https://ubuntu.com/security/notices/USN-8037-1

If the Ubuntu source meets requirements, prefer it. Otherwise document a
minimal vendor-source exception with its rationale and compatibility evidence.
Do not select a source from a website's "stable" label alone and do not
assume that changing HTTP to HTTPS recreates missing repository metadata.

The likely code touchpoints to audit are `scripts/setup-containers.sh`,
`scripts/lab-tools/dnsdist.sh`, `configs/dnsdist/`, and `configs/apt/`.
This is an investigation list, not an approved patch-file list. Define the
exact implementation scope after examining the checkout.

P1 acceptance:

- [ ] Keep dnsdist as the platform's public dispatcher.
- [ ] Remove mandatory unused PowerDNS sources only after consumer review.
- [ ] Install from an available, authenticated, security-reviewed source.
- [ ] Verify the actual generated configuration with the selected binary.
- [ ] Test UDP/TCP, intended IPv4/IPv6, group routing, and parent DS routing.
- [ ] Preserve PHP authorization and the bounded validation behavior.
- [ ] Complete Type 2 DS add/delete and cross-group authorization tests.
- [ ] Record timings and avoid repeated full deployments during diagnosis.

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

The successful Type 1 run is dated 2026-12-08 in the supplied cloud-init log.
The repository failure is dated 2026-12-09. No equivalently configured
pre-hotfix benchmark is available to attribute total deployment overhead.

## 4. Execution and integration boundaries

Keep the PHP hotfix commits, P0 documentation, P1 source remediation, and P2
policy consumers separate. Do not merge unfinished Foundation 1B into stable
`nico` to solve this repository problem.

The documentation batch is intended for the clean `nico-php-hardening`
worktree at the recorded checkpoint. Validate and review it before commit;
no applicator may stage, commit, push, or alter the neighboring worktree.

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
