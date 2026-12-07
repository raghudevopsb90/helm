# 04: Release lifecycle: revisions, rollback, failed upgrades

## Every change is a revision

A release is a series of revisions. Each `install`, `upgrade` and `rollback` adds one. Helm keeps all of them, so you can compare them and go back to any of them.

This topic needs a running release. Install one with the chart's defaults, and wait for it to roll out:

```bash
helm install demo podinfo/podinfo --version 6.17.0 -n podinfo --create-namespace
kubectl -n podinfo rollout status deploy/demo-podinfo
helm history demo -n podinfo
```

Revision 1 is the install.

## Upgrade

`values/scaled.yaml` sets `replicaCount: 3`. Pin the chart version on every upgrade, or Helm may pick a newer chart:

```bash
helm upgrade demo podinfo/podinfo --version 6.17.0 -n podinfo -f values/scaled.yaml
kubectl -n podinfo rollout status deploy/demo-podinfo
helm history demo -n podinfo
kubectl -n podinfo get pods
```

Revision 2 is the upgrade. There should be three pods.

## Rollback

```bash
helm rollback demo 1 -n podinfo
kubectl -n podinfo rollout status deploy/demo-podinfo
helm history demo -n podinfo
```

Rollback does not rewind the history. It adds revision 3, which has revision 1's content. The record of what happened stays complete.

## Read what a revision contained

`helm get manifest` prints the YAML Helm applied for a given revision:

```bash
helm get manifest demo -n podinfo --revision 1 | grep "replicas:"
helm get manifest demo -n podinfo --revision 2 | grep "replicas:"
```

## A failed upgrade

Point the upgrade at an image tag that does not exist. The new pods cannot start:

```bash
helm upgrade demo podinfo/podinfo --version 6.17.0 -n podinfo --set image.tag=9.9.9 --wait --timeout 60s
helm status demo -n podinfo
kubectl -n podinfo get pods
```

The release is marked failed. The old pods may still be running, because Kubernetes keeps them until the new ones are ready.

Go back to the last good revision:

```bash
helm rollback demo 2 -n podinfo --wait
```

## Atomic upgrades

`--atomic` rolls back on its own if the upgrade fails. Use it in pipelines, where nobody is watching:

```bash
helm upgrade demo podinfo/podinfo --version 6.17.0 -n podinfo --set image.tag=9.9.9 --atomic --timeout 60s
helm history demo -n podinfo
```

The history shows the failed attempt, then a rollback that Helm ran for you.

## Clean up

```bash
kubectl delete namespace podinfo
```

## Next

Topic 05 compares what would change before you upgrade.
