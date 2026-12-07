# 13: Dependencies

A chart can use other charts. A chart it uses is a **subchart**. Helm installs the parent and its subcharts as one release.

This topic adds `cache/`, a single redis chart, as a subchart of `webapp/`.

## Three pieces connect them

1. **`Chart.yaml`** lists the dependency under `dependencies:`. `repository: "file://../cache"` points at a folder. A real chart would use an `https://` or `oci://` repository.
2. **`values.yaml`** has a `cache:` key. Everything under it is passed to the subchart, as if it were that chart's own `values.yaml`.
3. **`condition: cache.enabled`** ties them together. When the value is false, Helm skips the subchart.

The subchart's own `values.yaml` holds its defaults. The parent overrides them under `cache:`.

## Download the dependency

Helm does not fetch dependencies on install. Run this after you change `Chart.yaml`. It packages `cache/` into `webapp/charts/` and writes `Chart.lock`:

```bash
helm dependency list webapp
helm dependency update webapp
ls webapp/charts
```

The `.tgz` is ignored by git. `Chart.lock` is committed, because it records the exact versions, so everyone gets the same ones.

## Render

Two Deployments and two Services when the cache is on. One of each when it is off:

```bash
helm lint webapp
helm template demo webapp -n webapp | grep "^kind: Deployment" | wc -l
helm template demo webapp -n webapp --set cache.enabled=false | grep "^kind: Deployment" | wc -l
```

## Install

```bash
helm install demo webapp -n webapp --create-namespace
kubectl -n webapp rollout status deploy/demo-webapp
kubectl -n webapp rollout status deploy/demo-cache
kubectl -n webapp get deploy,svc
```

The redis Deployment is `demo-cache`. The app is `demo-webapp`. They are separate objects, and you can tell which subchart made each one by its name.

## Turn the subchart off

```bash
helm upgrade demo webapp -n webapp --set cache.enabled=false
kubectl -n webapp get deploy
```

Only `demo-webapp` is left. Turn it back on with `--set cache.enabled=true` to bring it back.

## Clean up

```bash
helm uninstall demo -n webapp
kubectl -n webapp delete job demo-webapp-migrate --ignore-not-found
kubectl delete namespace webapp
```

## Next

Topic 14 ships a custom resource, and the CRD it needs.
