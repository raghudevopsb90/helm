# 02: Inspect a chart before you use it

A chart is templates plus values until Helm renders it. Reading the rendered YAML shows exactly what would reach the cluster. Build this habit before you use a chart you did not write.

## Pull the chart to a folder

`--untar` unpacks the chart so you can read its templates. The folder is ignored by git. Helm does not overwrite a folder that already exists, so if you ran this before, remove the old copy first with `rm -rf podinfo`.

```bash
helm pull podinfo/podinfo --version 6.17.0 --untar --untardir .
ls podinfo podinfo/templates
```

Open `podinfo/templates/deployment.yaml`. `{{ .Values.replicaCount }}` is where a value lands.

## Lint

`helm lint` checks the chart's structure and templates:

```bash
helm lint podinfo
```

## Render

Render with a release name and namespace. Nothing is sent anywhere:

```bash
helm template demo podinfo -n podinfo | head -60
```

Render only one file when the chart has many:

```bash
helm template demo podinfo -n podinfo --show-only templates/service.yaml
```

Change a value and check it reached the output:

```bash
helm template demo podinfo -n podinfo --set ui.message="rendered only" | grep "rendered only"
```

## Three levels of checking

| Command | Talks to the cluster? | What it checks |
|---|---|---|
| `helm template` | No | Renders YAML locally |
| `helm install --dry-run` | No | Same render, with release info added |
| `helm install --dry-run=server` | Yes | The API server validates each object. Nothing is created |

The server dry run needs a cluster. It uses your kubeconfig:

```bash
helm install check-only ./podinfo -n podinfo --create-namespace --dry-run=server
helm list -n podinfo
```

`helm list` shows nothing, because a dry run creates no release. Remove the namespace if the dry run created it:

```bash
kubectl delete namespace podinfo --ignore-not-found
```

## Next

Topic 03 changes what gets rendered, using values.
