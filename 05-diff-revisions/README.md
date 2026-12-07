# 05: Diff before you upgrade

Before you upgrade, see what would change. Two checks, and neither needs a plugin.

## Set up a release

```bash
helm install demo podinfo/podinfo --version 6.17.0 -n podinfo --create-namespace
kubectl -n podinfo rollout status deploy/demo-podinfo
```

`values/next.yaml` is the change you plan to make. It sets three replicas and a new message.

```bash
cat values/next.yaml
```

## Check 1: the live release against the next render

Save what is running now. `helm get manifest` returns the YAML Helm applied. Render the planned change with the same version. `--skip-tests` leaves out the test Pods, which have random names and are not part of the release:

```bash
helm get manifest demo -n podinfo > live.yaml
helm template demo podinfo/podinfo --version 6.17.0 -n podinfo -f values/next.yaml --skip-tests > next.yaml
diff live.yaml next.yaml
```

`diff` exits with `1` when the files differ. That is the normal result here, not an error. Read the output: the lines starting with `<` are in the live release, and `>` lines are in the planned one.

## Check 2: two revisions of the same release

After an upgrade, compare any two revisions:

```bash
helm upgrade demo podinfo/podinfo --version 6.17.0 -n podinfo -f values/next.yaml
kubectl -n podinfo rollout status deploy/demo-podinfo
helm get manifest demo -n podinfo --revision 1 > rev1.yaml
helm get manifest demo -n podinfo --revision 2 > rev2.yaml
diff rev1.yaml rev2.yaml
```

## Why it matters

A chart can change more than the value you edited. A new chart version can change labels, selectors or image tags. Those are hard to spot in the values file, and the diff shows them.

## Clean up

```bash
kubectl delete namespace podinfo
rm -f live.yaml next.yaml rev1.yaml rev2.yaml
```

## Next

Topic 06 stops using other people's charts, and writes one.
