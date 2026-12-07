# 14: CRDs: shipping custom resources

A **CustomResourceDefinition** (CRD) teaches the cluster a new kind of object. Once a CRD exists, you can create objects of that kind, such as a `Widget`, like any other.

A chart that ships its own CRD has a problem: the CRD must exist before the templates that use it. Helm handles this with the `crds/` folder.

## How `crds/` works

- Helm installs every file in `crds/` **before** it renders any template.
- Helm installs them on `helm install` only. **It does not update them on `helm upgrade`.**
- `helm uninstall` does **not** delete them. The CRD and every object of that kind stay in the cluster.
- `--skip-crds` on install skips them, for clusters where a platform team manages CRDs.

The files in `crds/` are plain YAML, not templates. They cannot use `{{ }}`.

## The files

`webapp/crds/widget.yaml` defines `widgets.learn.example.com`, with a `size` field.

`webapp/templates/widget.yaml` creates one `Widget` from the release. It needs the CRD to exist, which is why the CRD is in `crds/`.

The chart also has the cache dependency from topic 13, so download it first:

```bash
cd ../14-crds
helm dependency update webapp
helm lint webapp
helm template demo webapp -n webapp | grep "^kind: Widget"
```

## Install

```bash
helm install demo webapp -n webapp --create-namespace
kubectl -n webapp rollout status deploy/demo-webapp
kubectl get crd widgets.learn.example.com
kubectl -n webapp get widgets
kubectl -n webapp get widget demo-webapp -o yaml | grep "size:"
```

## Upgrade does not change the CRD

Edit the CRD's description in `crds/widget.yaml`. Change it to something visible:

```yaml
description: Units, now measured in pallets
```

Upgrade the release, then read the CRD in the cluster:

```bash
helm upgrade demo webapp -n webapp
kubectl get crd widgets.learn.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.size.description}{"\n"}'
```

The text is the old one. Helm skipped the CRD on upgrade. To change a CRD, apply it yourself, or ship it in a separate chart that a platform team owns.

Restore the description after the check, so the folder matches the rest of the course.

## Clean up

`uninstall` leaves the CRD behind. Remove it yourself, and every `Widget` with it:

```bash
helm uninstall demo -n webapp
kubectl delete crd widgets.learn.example.com
kubectl delete namespace webapp
```

## Next

Topic 15 packages the chart and pushes it to a registry.
