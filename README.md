# helm

Helm topics in teaching order. Each topic builds on the ones above it and uses only what they taught.

Topics are about Helm: charts, values, templating, releases, testing, dependencies, CRDs, and packaging. Installing and removing charts appear only where a topic needs a running release.

Run the cluster-based topics on the kind cluster from `kubernetes/01-kind-cluster`. Helm 3 is pinned to `v3.20.0`. `setup/install.sh` installs it on the EC2 box.

## Part 1: Using charts

| # | Topic | Needs first |
|---|---|---|
| 01 | Charts, releases and repositories | |
| 02 | Inspect a chart before you use it | |
| 03 | Values and precedence | |
| 04 | Release lifecycle: revisions, rollback, failed upgrades | Deployment rollback |
| 05 | Diff before you upgrade | Release lifecycle |

## Part 2: Writing charts

| # | Topic | Needs first |
|---|---|---|
| 06 | Anatomy of a chart | Deployment, Service |
| 07 | Template functions: default, quote, required, toYaml | Anatomy of a chart |
| 08 | Control flow: with, range, if/else, variables | Template functions |
| 09 | Named templates and `_helpers.tpl` | Control flow |
| 10 | Values schema: validate inputs | Named templates |
| 11 | Hooks: a pre-install Job | Job, template helpers |
| 12 | Chart tests with `helm test` | Pod, Service, hooks |
| 13 | Dependencies: subcharts with `condition` | Hooks |
| 14 | CRDs: shipping custom resources | Dependencies |
| 15 | Packaging and OCI registries | Everything above |

## Setup

Install Helm on the EC2 box, as root:

```bash
sudo bash setup/install.sh
helm version
```

## How to run a topic

```bash
cd helm/08-control-flow
cat README.md
```

Each topic's README has the commands, in order, from inside its folder. Part 2 folders hold the whole chart as it stands at the end of that topic. Each one builds on the folder before it.

## About `--wait`

Helm's `--wait` can return before pods are ready. When a topic needs the app to be up, it also runs `kubectl rollout status`.

## Cleanup

Releases live in the cluster, not in these folders. Topics that install a release say how to remove it at the end.

Downloaded charts, dependency tarballs and rendered output are not committed. See `.gitignore`.
