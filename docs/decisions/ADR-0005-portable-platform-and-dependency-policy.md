# ADR-0005 - Portable Platform and Dependency Policy

**Status:** In Review

**Date:** 2026-12-09

**Implementation:** Planned; this documentation batch does not change deployment behavior.

## Context

OCTO-TE Labs must remain maintainable when its Ubuntu platform or individual
components change. An OS upgrade should primarily change a central platform
selection and a small, justified set of exceptions, not require coordinated
edits throughout installation scripts, validators, image selectors, and service
configuration.

The immediate trigger was an operator-reported failure on 2026-12-09 while
preparing `hostX` for the PHP hotfix Type 2 test. The configured PowerDNS
Recursor and dnsdist suites returned unavailable repository metadata. The
failure occurred during shared template preparation, before Type 2 DS
operations. It does not establish a Type 2 functional defect or prove that the
repositories were permanently withdrawn.

Existing code prepares PowerDNS Authoritative, Recursor, and dnsdist sources
in the shared template. Repository registration is not evidence that every
product is needed. dnsdist remains a required public DNS dispatcher; changing
its installation source must preserve its existing role, including DS queries
to the parent authority.

## Decision

### 1. Distribution packages first

Prefer packages from the selected Ubuntu release when they meet the required
features, compatibility, and applicable security-maintenance requirements.
Do not pin every Ubuntu package revision by default. Select the current
candidate from the approved sources and record the full installed revision.

A distribution package is not automatically an acceptable security baseline.
Check the applicable advisories, source, support coverage, and whether fixes
are actually obtainable in the target host or container. Do not assume that
host subscription coverage automatically establishes container coverage.

Use an official vendor source only for a documented feature, compatibility,
security-coverage, or exercise requirement. Direct release artifacts retain
explicit version and integrity controls where that is the selected delivery
method. This is an exception policy, not a requirement to pin all dependencies.

### 2. One source of truth for platform decisions

Maintain a central platform selection with the intended OS, architecture, host
image selection, and container image selection. Keep component exceptions in
one dependency-policy location consumed by both installers and validators.
Do not duplicate release identifiers in keyring names, APT preferences,
repository definitions, package lists, and validation rules.

The implementation must distinguish intended policy from observed facts:

| Intended policy | Observed inventory |
|---|---|
| Supported Ubuntu release and architecture | OS identification inside each execution environment |
| Host AMI selection and LXD image source | Actual AMI ID and image fingerprints |
| Approved source for each required component | Installed package version and source metadata |
| Justified compatibility or security constraints | Configuration tests, runtime checks, and outcomes |

Read OS identification from `/etc/os-release` in the environment where the
package is installed [1]. Do not derive a container's distribution from the
host kernel or from the AMI alone. Unsupported combinations fail preflight;
a new distribution does not become supported merely because its codename
can be substituted into a URL.

For cloud templates that cannot read a runtime policy file, generate and
validate their platform selectors from the same maintained policy during
publication. Do not introduce another independent manually maintained selector.
The physical schema and generator must be reviewed before implementation.

### 3. Small, explicit compatibility exceptions

Each exception must state the component and role, selected source, reason,
applicable platform, required behavior, integrity or trust mechanism, and
review/removal condition. A version bound must correspond to a known
requirement; it must not merely preserve the first version tested.

Security constraints are scoped to distribution, release, source package,
architecture where relevant, and advisory. A PHP floor validated for Noble
must not be reused as a universal PHP safety test on another Ubuntu release.
Ubuntu backports security corrections, so the upstream version banner alone
is not an adequate security decision [2].

Resolve the selected PHP runtime, service, and socket consistently, then pass
that result to nginx and health checks. Do not pick an arbitrary installed
socket when multiple runtimes exist.

### 4. Keep optional sources out of unrelated roles

Register and refresh external sources only in the role or build phase that
needs them. The target design does not require every descendant of `hostX`
to inherit unused Authoritative or Recursor sources merely because the
platform uses dnsdist.

Before removing a source, inventory its consumers in platform scripts,
exercise scripts, configurations, and relevant training material. A package
used by a deliberate workshop remains available through an explicit
capability; it does not become a mandatory global dependency.

Cache or prepare verified packages once per build where practical. Scoping a
source to a role must not create unnecessary repeated index downloads for
every participant group.

### 5. Controlled resolution, not silent substitution

A normal deployment uses the approved source policy. It does not discover a
new upstream release series and silently migrate to it. It does not fall
back to an older distribution package, a different vendor, unsigned
metadata, or development builds when the chosen source fails.

Source selection is a maintenance decision made before deployment. New
revisions within an approved package source may be accepted under its policy;
changing that source or any required series selector requires deliberate
review and regression tests. No new blanket major-version constraints are
introduced without a compatibility justification.

### 6. Validate behavior and retain necessary security gates

Keep checks for the functionality needed by the LAB, including configuration
acceptance, service/socket selection, DNS routing over UDP and TCP, intended
IPv4/IPv6 behavior, group authorization, and DS routing and operations.

Retain applicable security floors and artifact integrity checks. Do not
weaken existing PHP controls or the identity artifact verification merely
to make a new OS or source pass. A policy migration replaces a constraint
only after validating an equivalent or better control.

### 7. Traceability is not exact reconstruction

Record the source-policy revision, Git commit, selected profile, host AMI,
container image fingerprints, installed package revisions, external artifact
hashes, effective endpoints, and validation results. Do not record passwords,
authentication material, private keys, or secrets.

An inventory enables diagnosis but does not preserve download availability.
Exact reconstruction additionally requires retained images/artifacts or
repository snapshots. Such preservation is optional for deployments that
need it, not a prerequisite to run every short-lived training LAB.

### 8. Deployment time is an acceptance criterion

Measure host preparation, template preparation, LAB creation, and validation
with monotonic elapsed timers where applicable. Distinguish stack creation,
boot-to-ready, module durations, and standalone repeat checks. Reuse existing
validation results when building reports; do not rerun the full matrix just
to print a summary.

Compare equivalent deployments: same profile, groups, instance type,
architecture, image selection, enabled capabilities, and measured boundaries.
A failed deployment is not a faster readiness result. A single sample is not
a performance guarantee.

Bound network operations and retries. Investigate duplicate APT refreshes
before removing them; a changed source set may require another refresh.
Keep fault injection, repeated installation, destructive lifecycle tests, and
browser matrices outside the normal deployment path. Advisory freshness
checks have a small bounded budget and must not block a working LAB; failure
to satisfy a required dependency or security check remains fatal.

### 9. OS migration is a tested platform promotion

For a future Ubuntu 26.04 migration:

1. Change the central platform selection for host and containers coherently.
2. Check source availability, security coverage, and the small exception set.
3. Test functionality, security, lifecycle, and equivalent timing boundaries.
4. Promote the tested platform with its evidence; preserve the previous
   supported selection for rollback where available.

This ADR does not switch the project to Ubuntu 26.04 and does not claim that
any new platform or dnsdist source has already passed these tests.

## Scope and boundaries

This decision complements the identity and deployment-reporting decisions
recorded as ADR-0003 and ADR-0004 in the `nico-auth` workstream. Their runtime
implementation and branch-local work are not imported by this batch. Existing
identity binary pins remain until a separately tested migration changes them.

dnsdist remains the DNS frontend. Its documentation supports independent
installation from either OS or vendor packages [3]. The current failing
source is not replaced by another hardcoded series as an architectural cure.
PowerDNS requires distribution/product/release-specific repositories, which
must be treated as a vendor exception when selected [4].

The PHP security hotfix, the immediate dnsdist source remediation, and the
central policy implementation are separate changes. Do not expand the PHP
hotfix into an untested whole-platform upgrade.

## Consequences

**Benefits:** fewer distributed edits, explicit dependency ownership, smaller
failure domains, clearer upgrades, and measurable deployment cost.

**Trade-offs:** distribution revisions may differ between deployments; vendor
sources can still have platform-specific requirements; security coverage must
be verified; configuration changes may still be necessary for a new OS.
Centralization reduces coordination work, not the need for testing.

## Validation and review criteria

- Installers and validators consume the same maintained platform decisions.
- Unused sources cannot block unrelated roles after the migration is complete.
- A source change passes its role-specific functional and security tests.
- Unsupported platforms and unavailable mandatory sources fail clearly.
- No automatic cross-source fallback or major-series discovery is introduced.
- dnsdist preserves group routing and parent-side DS handling.
- Identity and PHP security controls remain effective through migration.
- The report distinguishes observed versions from policy and never contains secrets.
- Timings identify what was measured and do not claim unmeasured improvements.

See [the implementation plan](../development/platform-portability-plan.md).
This ADR stays In Review until its detailed wording and implementation scope
are reviewed; user agreement on the direction is not evidence of runtime
completion.

## Sources

[1] systemd, OS identification: https://www.freedesktop.org/software/systemd/man/latest/os-release.html

[2] Canonical, security update and backport policy: https://documentation.ubuntu.com/security/security-updates/

[3] dnsdist, installation choices: https://www.dnsdist.org/install.html

[4] PowerDNS, repository structure and lifecycle: https://repo.powerdns.com/

References checked on 2026-12-09. Runtime observations in this ADR come from
operator-provided project logs; this document is not an independent audit of
the running AWS instances.
