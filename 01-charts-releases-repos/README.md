# 01: Charts, releases and repositories

## Three words

- **Chart**: a folder with `Chart.yaml`, `values.yaml` and `templates/`. It is the package.
- **Release**: one installed copy of a chart in a cluster, with a name you choose. The same chart can run as many releases.
- **Repository**: a web server that hosts charts and an `index.yaml` listing every chart and version.

Helm is a client. It has no server in the cluster. It renders the templates on your machine and sends the YAML to the API server, the same way `kubectl apply` does.

Helm records each release in the cluster. Helm 3 stores every revision as a Secret in the release's namespace, labelled with the release name. You can see them:

```bash
kubectl get secrets -A -l owner=helm
```

## Add a repository

`podinfo` is a small demo web app that ships with a maintained chart. We use it for the first topics.

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update
helm repo list
```

`helm repo update` downloads the index into a local cache. Search reads that cache, so run `update` before you search for new versions.

## Search

```bash
helm search repo podinfo
helm search repo podinfo/podinfo --versions | head -5
```

Pin a version in every command that changes a cluster. Without `--version`, Helm takes the newest chart.

## Read a chart's metadata

```bash
helm show chart podinfo/podinfo
helm show values podinfo/podinfo | head -40
```

`show values` prints every setting the chart accepts, with its default. Topic 03 explains how to override them.

## Next

Topic 02 looks inside a chart before anything is installed.
