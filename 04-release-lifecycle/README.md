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

## Why this topic does not cover failed upgrades

A failed upgrade needs a failure that Helm can see. Podinfo has no hook, and a pod that cannot pull its image does not make `helm upgrade` fail: Helm reported `Upgrade complete` for one. Topic 11 covers failed upgrades, using a hook that Helm does wait for.

`--atomic` is also not covered. In our tests it did not return the release to a good revision, so the history ended in failed revisions.

## Clean up

```bash
kubectl delete namespace podinfo
```

## Next

Topic 05 compares what would change before you upgrade.
