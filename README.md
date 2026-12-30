<picture>
  <source srcset="assets/logo/helm-charts-dark.svg" media="(prefers-color-scheme: dark)">
  <img src="assets/logo/helm-charts-light.svg" alt="The helm-charts logo: a ship's wheel with a light at its hub" width="96" height="96">
</picture>

# helm-charts

<https://github.com/gsuquet/helm-charts>, owned by [Gabriel Suquet](https://github.com/gsuquet).

## Project description

With helm-charts you can deploy an application on Kubernetes from a shared Helm chart instead of hand-written
manifests. Each folder `charts/<chart>/` is one chart with its own version, published as an OCI artifact to
`ghcr.io/gsuquet/charts/<chart>`.

| Chart | Description |
|---|---|
| [`workload`](charts/workload/README.md) | One app with its Service, volumes, NetworkPolicy and HTTPRoute, under `restricted` Pod Security |

## Who this project is for

This project is intended for the components of [`gsuquet/infra`](https://github.com/gsuquet/infra) and the tenants of
its clusters, who list a chart as a dependency of their own umbrella chart.

## Project dependencies

Before using helm-charts, ensure you have:

* [Helm](https://helm.sh/) 3.8 or later, to use a chart;
* [mise](https://mise.jdx.dev/), to change one: it installs every tool at the version pinned in
  [`.mise/config.toml`](.mise/config.toml) and its lockfile.

## Instructions for using helm-charts

Get started with helm-charts by reading the values of a chart:

```sh
helm show values oci://ghcr.io/gsuquet/charts/workload --version 0.1.0
```

### Install helm-charts

1. Clone the repository and install its tools.

    ```sh
    gh repo clone gsuquet/helm-charts
    cd helm-charts
    mise install
    pre-commit install --install-hooks
    ```

### Configure helm-charts

1. Each chart holds its tests beside its templates:

    ```text
    charts/<chart>/
    ├── Chart.yaml               name and version of the chart
    ├── values.yaml              defaults
    ├── values.schema.json       type and description of every value
    ├── templates/
    ├── ci/*-values.yaml         values that lint:charts lints, renders and validates
    └── tests/
        ├── *_test.yaml          unit tests of the chart
        └── <umbrella>/          chart that depends on this one, with its own tests/
    ```

2. To add a chart, create its folder with at least one `ci/*-values.yaml` and one `tests/*_test.yaml`: the checks and
   the release find it by its folder.

### Run helm-charts

1. Lint and test every chart:

    ```sh
    mise run lint:charts
    mise run test
    ```

2. Release a chart from `main`, once the pull request that bumps its version is merged, by pushing the tag
   `<chart>-<version>`:

    ```sh
    git switch main && git pull
    git tag workload-0.1.0
    git push origin workload-0.1.0
    ```

    [`release.yml`](.github/workflows/release.yml) refuses a tag outside `main`, a version other than the one of
    `Chart.yaml` and a version that is already published. It then pushes the chart and attests its provenance:

    ```sh
    gh attestation verify oci://ghcr.io/gsuquet/charts/workload:0.1.0 --owner gsuquet
    ```

### Troubleshoot helm-charts

| Issue | Solution |
|---|---|
| `lint:charts` reports that the chart version needs a bump | Raise `version` in the `Chart.yaml` of the chart you changed. |
| `helm pull` answers `unauthorized` or `denied` | Set the visibility of the package to public in its GitHub settings. |
| Renovate proposes no new version of a chart | GHCR gives no release date, so exempt `ghcr.io/gsuquet/charts/**` from `minimumReleaseAge` in the Renovate config of the consumer. |

## Contributing guidelines

[`ci.yml`](.github/workflows/ci.yml) and [`pr-title.yml`](.github/workflows/pr-title.yml) check every pull request:
title, secrets and typos always, and the chart, workflow, shell, YAML, JSON, TOML, Renovate and mise lockfile checks
when their files change. Every check is a mise task of [`.mise/tasks/`](.mise/tasks/); `mise tasks` lists them. Run
the same checks locally:

```sh
pre-commit run --all-files
mise run lint:lock
```

Use conventional commits and squash pull requests. Work is tracked in [infra issues](https://github.com/gsuquet/infra/issues).

## Additional documentation

* [`gsuquet/infra`](https://github.com/gsuquet/infra): the clusters and components that use the charts.
* [Use OCI-based registries](https://helm.sh/docs/topics/registries/): how Helm pulls the charts.

## How to get help

* [infra issues](https://github.com/gsuquet/infra/issues)

## Terms of use

helm-charts is licensed under the [LICENSE](LICENSE).
