# 15: Packaging and OCI registries

A chart you can install from your laptop is a chart. A chart another team can install is a **package** in a registry with a version.

## Package

`helm package` builds a `.tgz` from a chart folder. It reads the name and version from `Chart.yaml`. `--version` overrides the version for this package only, so the source folder does not change:

```bash
cd ../14-crds
helm dependency update webapp
cd ../15-package-and-oci
helm package ../14-crds/webapp --version 0.2.0 --destination dist
ls dist
```

Packaging runs `lint` first, so a broken chart does not get packaged.

## Run a local registry

Helm 3 stores charts in OCI registries, the same kind of registry that holds container images. For this topic, run one on the EC2 box. Port 5050 is used, because macOS uses port 5000 for AirPlay:

```bash
docker run -d --name learn-helm-registry -p 5050:5000 registry:2
```

## Push

```bash
helm push dist/webapp-0.2.0.tgz oci://localhost:5050/charts --plain-http
```

`--plain-http` is for a local registry without TLS. Do not use it against a real registry.

## Pull and inspect

```bash
helm show chart oci://localhost:5050/charts/webapp --version 0.2.0 --plain-http
mkdir -p dist-pulled
helm pull oci://localhost:5050/charts/webapp --version 0.2.0 --plain-http --destination dist-pulled
ls dist-pulled
```

## Install from the registry

Install with the same command you would use for a chart in a repository. The chart is downloaded from the registry first:

```bash
helm install demo oci://localhost:5050/charts/webapp --version 0.2.0 -n webapp --create-namespace --plain-http
kubectl -n webapp rollout status deploy/demo-webapp
helm list -n webapp
```

## Versions

Each `--version` is a separate chart in the registry. Pin the one you tested, the same way you pinned podinfo in earlier topics. A chart you change must get a new version, because the old version name now points at old content.

## Clean up

```bash
helm uninstall demo -n webapp
kubectl delete namespace webapp
docker rm -f learn-helm-registry
rm -rf dist dist-pulled
```

## Next

That is the last topic. You can now read a chart, use it, write one, test it, package it, and publish it.
