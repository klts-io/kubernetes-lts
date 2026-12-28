

# KLTS
KLTS, known as Kubernetes Long Term Support, provides free maintenance support for early Kubernetes versions. After the Kubernetes community ends maintenance, KLTS maintains a version for 3 more years by default. 1.18 is maintained through 2027 Q2, and 1.23 is maintained through 2027-12-31. KLTS actively fixes CVE vulnerabilities and critical bugs, to help many enterprise users stay with early Kubernetes versions. See the [maintenance plan](https://klts.io/docs/maintenance-plan/) for the current windows.

----

## To start using KLTS

### Available KLTS Versions
The table lists each published KLTS line, its maintenance end date, the last published LTS release and date, and whether that minor version is still maintained. Image and package badges link to the release notes. Dates are the GitHub release publish dates. Full windows are on the [maintenance plan](https://klts.io/docs/maintenance-plan/).

Status: 🟢 Maintained · 🟡 Maintained, ends in 2027 · 🔴 Ended

| Version | Status | Maintenance end | Last published | Images | Packages |
|-|-|-|-|-|-|
|v1.34.13|🟢 Maintained|2029-10-27|2026-12-23|[![v1.34.13-lts.0](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.34.13-lts.0)](https://klts.io/docs/kubernetes/releases/v1.34/v1.34.13-lts.0/)|[![v1.34.13-lts.0](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.34.13-lts.0)](https://klts.io/docs/kubernetes/releases/v1.34/v1.34.13-lts.0/)|
|v1.33.13|🟢 Maintained|2029-06-28|2026-12-23|[![v1.33.13-lts.0](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.33.13-lts.0)](https://klts.io/docs/kubernetes/releases/v1.33/v1.33.13-lts.0/)|[![v1.33.13-lts.0](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.33.13-lts.0)](https://klts.io/docs/kubernetes/releases/v1.33/v1.33.13-lts.0/)|
|v1.32.13|🟢 Maintained|2029-02-28|2026-12-22|[![v1.32.13-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.32.13-lts.3)](https://klts.io/docs/kubernetes/releases/v1.32/v1.32.13-lts.3/)|[![v1.32.13-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.32.13-lts.3)](https://klts.io/docs/kubernetes/releases/v1.32/v1.32.13-lts.3/)|
|v1.31.14|🟢 Maintained|2028-11-11|2026-12-23|[![v1.31.14-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.31.14-lts.3)](https://klts.io/docs/kubernetes/releases/v1.31/v1.31.14-lts.3/)|[![v1.31.14-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.31.14-lts.3)](https://klts.io/docs/kubernetes/releases/v1.31/v1.31.14-lts.3/)|
|v1.30.14|🟢 Maintained|2028-07-15|2026-12-23|[![v1.30.14-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.30.14-lts.3)](https://klts.io/docs/kubernetes/releases/v1.30/v1.30.14-lts.3/)|[![v1.30.14-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.30.14-lts.3)](https://klts.io/docs/kubernetes/releases/v1.30/v1.30.14-lts.3/)|
|v1.29.15|🟢 Maintained|2028-02-28|2026-12-23|[![v1.29.15-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.29.15-lts.3)](https://klts.io/docs/kubernetes/releases/v1.29/v1.29.15-lts.3/)|[![v1.29.15-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.29.15-lts.3)](https://klts.io/docs/kubernetes/releases/v1.29/v1.29.15-lts.3/)|
|v1.28.15|🟡 Maintained|2027-10-22|2026-12-24|[![v1.28.15-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.28.15-lts.4)](https://klts.io/docs/kubernetes/releases/v1.28/v1.28.15-lts.4/)|[![v1.28.15-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.28.15-lts.4)](https://klts.io/docs/kubernetes/releases/v1.28/v1.28.15-lts.4/)|
|v1.27.16|🟡 Maintained|2027-07-16|2026-12-24|[![v1.27.16-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.27.16-lts.3)](https://klts.io/docs/kubernetes/releases/v1.27/v1.27.16-lts.3/)|[![v1.27.16-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.27.16-lts.3)](https://klts.io/docs/kubernetes/releases/v1.27/v1.27.16-lts.3/)|
|v1.26.15|🟡 Maintained|2027-02-28|2026-12-24|[![v1.26.15-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.26.15-lts.3)](https://klts.io/docs/kubernetes/releases/v1.26/v1.26.15-lts.3/)|[![v1.26.15-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.26.15-lts.3)](https://klts.io/docs/kubernetes/releases/v1.26/v1.26.15-lts.3/)|
|v1.25.16|🔴 Ended|2026-10-28|2026-12-24|[![v1.25.16-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.25.16-lts.3)](https://klts.io/docs/kubernetes/releases/v1.25/v1.25.16-lts.3/)|[![v1.25.16-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.25.16-lts.3)](https://klts.io/docs/kubernetes/releases/v1.25/v1.25.16-lts.3/)|
|v1.24.17|🔴 Ended|2026-07-28|2026-12-24|[![v1.24.17-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.24.17-lts.3)](https://klts.io/docs/kubernetes/releases/v1.24/v1.24.17-lts.3/)|[![v1.24.17-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.24.17-lts.3)](https://klts.io/docs/kubernetes/releases/v1.24/v1.24.17-lts.3/)|
|v1.23.17|🟡 Maintained|2027-12-31|2026-12-24|[![v1.23.17-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.23.17-lts.3)](https://klts.io/docs/kubernetes/releases/v1.23/v1.23.17-lts.3/)|[![v1.23.17-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.23.17-lts.3)](https://klts.io/docs/kubernetes/releases/v1.23/v1.23.17-lts.3/)|
|v1.22.17|🔴 Ended|2025-12-08|2026-12-24|[![v1.22.17-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.22.17-lts.3)](https://klts.io/docs/kubernetes/releases/v1.22/v1.22.17-lts.3/)|[![v1.22.17-lts.3](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.22.17-lts.3)](https://klts.io/docs/kubernetes/releases/v1.22/v1.22.17-lts.3/)|
|v1.21.14|🔴 Ended|2025-06-28|2026-12-24|[![v1.21.14-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.21.14-lts.4)](https://klts.io/docs/kubernetes/releases/v1.21/v1.21.14-lts.4/)|[![v1.21.14-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.21.14-lts.4)](https://klts.io/docs/kubernetes/releases/v1.21/v1.21.14-lts.4/)|
|v1.20.15|🔴 Ended|2025-02-28|2026-12-24|[![v1.20.15-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.20.15-lts.4)](https://klts.io/docs/kubernetes/releases/v1.20/v1.20.15-lts.4/)|[![v1.20.15-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.20.15-lts.4)](https://klts.io/docs/kubernetes/releases/v1.20/v1.20.15-lts.4/)|
|v1.19.16|🔴 Ended|2024-10-28|2026-12-24|[![v1.19.16-lts.5](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.19.16-lts.5)](https://klts.io/docs/kubernetes/releases/v1.19/v1.19.16-lts.5/)|[![v1.19.16-lts.5](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.19.16-lts.5)](https://klts.io/docs/kubernetes/releases/v1.19/v1.19.16-lts.5/)|
|v1.18.20|🟡 Maintained|2027-06-30|2026-12-24|[![v1.18.20-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.18.20-lts.4)](https://klts.io/docs/kubernetes/releases/v1.18/v1.18.20-lts.4/)|[![v1.18.20-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.18.20-lts.4)](https://klts.io/docs/kubernetes/releases/v1.18/v1.18.20-lts.4/)|
|v1.17.17|🔴 Ended|2024-01-13|2026-12-24|[![v1.17.17-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.17.17-lts.4)](https://klts.io/docs/kubernetes/releases/v1.17/v1.17.17-lts.4/)|[![v1.17.17-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.17.17-lts.4)](https://klts.io/docs/kubernetes/releases/v1.17/v1.17.17-lts.4/)|
|v1.16.15|🔴 Ended|2023-09-02|2026-12-24|[![v1.16.15-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.16.15-lts.4)](https://klts.io/docs/kubernetes/releases/v1.16/v1.16.15-lts.4/)|[![v1.16.15-lts.4](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.16.15-lts.4)](https://klts.io/docs/kubernetes/releases/v1.16/v1.16.15-lts.4/)|
|v1.15.12|🔴 Ended|2023-05-06|2021-11-24|[![v1.15.12-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.15.12-lts.1)](https://klts.io/docs/kubernetes/releases/v1.15/v1.15.12-lts.1/)|[![v1.15.12-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.15.12-lts.1)](https://klts.io/docs/kubernetes/releases/v1.15/v1.15.12-lts.1/)|
|v1.14.10|🔴 Ended|2022-12-11|2021-11-24|[![v1.14.10-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.14.10-lts.1)](https://klts.io/docs/kubernetes/releases/v1.14/v1.14.10-lts.1/)|[![v1.14.10-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.14.10-lts.1)](https://klts.io/docs/kubernetes/releases/v1.14/v1.14.10-lts.1/)|
|v1.13.12|🔴 Ended|2022-10-15|2021-11-24|[![v1.13.12-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.13.12-lts.1)](https://klts.io/docs/kubernetes/releases/v1.13/v1.13.12-lts.1/)|[![v1.13.12-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.13.12-lts.1)](https://klts.io/docs/kubernetes/releases/v1.13/v1.13.12-lts.1/)|
|v1.12.10|🔴 Ended|2022-07-08|2021-11-24|[![v1.12.10-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.12.10-lts.1)](https://klts.io/docs/kubernetes/releases/v1.12/v1.12.10-lts.1/)|[![v1.12.10-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.12.10-lts.1)](https://klts.io/docs/kubernetes/releases/v1.12/v1.12.10-lts.1/)|
|v1.11.10|🔴 Ended|2022-05-01|2021-11-24|[![v1.11.10-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.11.10-lts.1)](https://klts.io/docs/kubernetes/releases/v1.11/v1.11.10-lts.1/)|[![v1.11.10-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.11.10-lts.1)](https://klts.io/docs/kubernetes/releases/v1.11/v1.11.10-lts.1/)|
|v1.10.13|🔴 Ended|2022-02-13|2021-11-24|[![v1.10.13-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-images.yml/badge.svg?branch=v1.10.13-lts.1)](https://klts.io/docs/kubernetes/releases/v1.10/v1.10.13-lts.1/)|[![v1.10.13-lts.1](https://github.com/klts-io/kubernetes-lts/actions/workflows/releases-package.yml/badge.svg?branch=v1.10.13-lts.1)](https://klts.io/docs/kubernetes/releases/v1.10/v1.10.13-lts.1/)|

1.18 is maintained through 2027 Q2, recorded here as 2027-06-30. 1.23 is maintained through 2027-12-31. Ended versions remain downloadable; they are no longer in the active `must: true` set.

### Special versions

KLTS maintains the last patch version of each minor line, such as v1.20.15. If you run an earlier patch version, move to the KLTS release of the same minor line first.

If you cannot move, open a [special version request](https://github.com/klts-io/kubernetes-lts/issues/new?template=special-version.yaml). Requests are handled case by case, and a maintainer must accept one before work starts. An accepted request records:

- an owner who adapts and tests the patches
- the fixes in scope
- an end date for support

Special versions are not covered by the maintenance windows above and get no scheduled CI runs. This table lists the ones published so far.

| Version | Status | Last published | Use instead |
|-|-|-|-|
|[v1.20.2-lts.2](https://github.com/klts-io/kubernetes-lts/releases/tag/v1.20.2-lts.2)|🔴 Ended|2022-03-21|v1.20.15-lts.4|

### CVE Source

- [CVEs that were cherry-pick approved and merged after pull requests](https://github.com/kubernetes/kubernetes/pulls?q=is%3Apr+is%3Amerged+label%3Acherry-pick-approved+CVE)

- [CVEs that were found and fixed recently](https://www.cvedetails.com/vulnerability-list/vendor_id-15867/product_id-34016/Kubernetes-Kubernetes.html)

- [Kubernetes-related CVEs that were found and listed on cve.org recently](https://cve.mitre.org/cgi-bin/cvekey.cgi?keyword=Kubernetes)



### Documents

- [Portal and Docs](https://klts.io/docs/)
- [Maintenance plan](https://klts.io/docs/maintenance-plan/)
- [Install Guide](https://klts.io/docs/install/)
- [endoflife.date](https://endoflife.date/kubernetes)

-----------------------

## To start contributing KLTS

### Check out the specified patch release

You can directly check out the specified release by running the following code. For details about the releases provided by KLTS, see [./releases.yml](https://github.com/klts-io/kubernetes-lts/blob/master/releases.yml)

``` bash
make v1.19.16-lts.5
```

### Build

Since the repos branch is used as a software source for RPM and DEB and direct cloning is very large, you can try to only clone a single branch as follows.

``` bash
git clone --single-branch -b main https://github.com/klts-io/kubernetes-lts
```

#### Build image
Run the following code to build your image:

``` bash
make build-image
```

Check more images from [Images artifacts](https://github.com/orgs/klts-io/packages?repo_name=kubernetes-lts).

#### Build client and server
Run the following code to build the client and server:

``` bash
make build-binaries
```
#### Official patch release
For details about Kubernetes patch releases, see [patch release](https://kubernetes.io/releases/patch-releases/).

### Add a special version

A special version is a normal `releases.yml` entry on an earlier upstream tag. It needs no branch, because the publish workflows run from the release tag.

1. Add two entries to `releases.yml`. Keep `must: false`, and put the owner, end date, and issue link in the comment.

``` yaml
  - name: v1.20.2-lts.3
    base_release: v1.20.2-ci
    must: false # special version; owner @someone, ends YYYY-MM-DD, issue link
    patches: []

  - name: v1.20.2-ci
    base_release: v1.20.2
    patches:
      - no-delete-images.1.24
```

2. Start from the patch list of the last patch version in the same minor line. Patches that conflict need their own variant, for example `patches/<name>.1.20.2.patch`.
3. Check that the patches apply with `make verify-patch RELEASES="v1.20.2-lts.3"`.
4. Open a pull request. CI tests the new `-lts` entry. In a later pull request that changes only the `-ci` entry or a patch file, comment `/test v1.20.2-lts.3` to test it.
5. After the merge, a maintainer pushes the `v1.20.2-lts.3` tag, which publishes the images, packages, and source.
6. Create the GitHub release with release notes, and update the [special versions](#special-versions) table.

### CI verification

Verify runs only the LTS releases affected by a change:

- Pull requests and merges to `main` select releases from the changed files in `releases.yml`, `patches/`, and shared build files.
- Documentation-only changes run patch format checks and skip version tests.
- A `/test` comment on a pull request can override the selection, for example `/test 1.28`, `/test v1.28.15-lts.4`, or `/test all`.
- A `must: false` release runs when its own `releases.yml` entry is added or changed, when its tag is pushed, or when `/test` or the workflow dispatch names it, for example `/test v1.20.15-lts.4` or `/test 1.20.15`. A minor version such as `1.28` and `all` select only `must: true` releases.
- Pushing a `v*` release tag verifies that exact release. Image, package, and source publish workflows stay tag-scoped.
- Use the Verify workflow dispatch input `release` to run one release, several releases, or `all`.
- A weekday schedule still runs the full `must: true` set.

Local selection and patch checks:

``` bash
./hack/select_releases.sh --event pull_request --changed-file patches/nokmem.1.20.patch
make verify-patch RELEASES="v1.28.15-lts.4"
make test-select-releases
```

## Contributors

<a href="https://github.com/klts-io/kubernetes-lts/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=klts-io/kubernetes-lts" />
</a>

Made with [contrib.rocks](https://contrib.rocks).

## Origin

Originally created by DaoCloud on 2021-07-18; see the public repository history at
[klts-io/kubernetes-lts](https://github.com/klts-io/kubernetes-lts) for provenance.

## License

Licensed under the Apache License, Version 2.0.

Copyright 2021-2026 the KLTS.io Authors. All rights reserved.
