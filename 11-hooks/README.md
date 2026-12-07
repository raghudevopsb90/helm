# 11: Hooks

Most objects in a chart are installed together, and their order does not matter. Some steps must finish first: a database migration before the new app starts, or a cleanup after an upgrade.

A **hook** is an ordinary object with a `helm.sh/hook` annotation. The annotation says when Helm runs it:

| Hook | Runs |
|---|---|
| `pre-install` | before any object of the release is created |
| `post-install` | after the objects are created |
| `pre-upgrade` / `post-upgrade` | the same, around an upgrade |
| `pre-delete` / `post-delete` | the same, around an uninstall |

This chart adds `templates/db-migrate-job.yaml`, a Job that runs before the Deployment on install and before each upgrade. The Job is the one from Kubernetes topic 20.

## The annotations

- `helm.sh/hook-weight`: when several hooks share a point, lower weights run first. Helm then sorts by name.
- `helm.sh/hook-delete-policy`: when Helm removes the hook object.
  - `before-hook-creation` removes the old Job before the next run. This chart uses it, and it keeps the finished Job so you can read its logs.
  - `hook-succeeded` removes the Job as soon as it finishes. It is tidier, but the logs go with it.

Helm waits for a hook Job to finish before it creates the rest. A failed hook fails the release.

## The Job's Pod has its own label

The Job's Pod gets the label `app.kubernetes.io/component: migrate`, not the selector labels. The Service selects Pods by the selector labels. A migration Pod with those labels would receive traffic while it runs.

## Render

```bash
helm lint webapp
helm template demo webapp -n webapp | grep -n "helm.sh/hook"
helm template demo webapp -n webapp --set migrate.seconds=2 | grep "sleep"
```

## Install and read the Job's log

```bash
helm install demo webapp -n webapp --create-namespace
kubectl -n webapp get jobs,pods
kubectl -n webapp logs job/demo-webapp-migrate
```

You should see `migrating demo` and then `done`.

## Upgrade runs the hook again

```bash
helm upgrade demo webapp -n webapp --set replicaCount=2
kubectl -n webapp rollout status deploy/demo-webapp
kubectl -n webapp logs job/demo-webapp-migrate
```

## A failed hook fails the upgrade

Helm waits for the hook Job. If the Job never completes, the upgrade fails. Give the migration an image that does not exist, and set a timeout so the wait ends:

```bash
helm upgrade demo webapp -n webapp --set migrate.image=busybox:does-not-exist --timeout 60s
helm status demo -n webapp
helm history demo -n webapp
```

The release is `failed`, and the history says `pre-upgrade hooks failed`. The app is still running the previous version, because the Deployment was never changed.

Recover by rolling back to the last good revision:

```bash
helm rollback demo 1 -n webapp --wait
helm status demo -n webapp
```

Rollback runs without the bad hook, so the release is `deployed` again. Remove the broken Job from the failed attempt, because nothing deletes it:

```bash
kubectl -n webapp delete job demo-webapp-migrate --ignore-not-found
```

## Clean up

Helm does **not** remove the migration Job when you uninstall. The delete policy only clears it before the next hook run. Remove it yourself:

```bash
helm uninstall demo -n webapp
kubectl -n webapp delete job demo-webapp-migrate
kubectl delete namespace webapp
```

## Next

Topic 12 tests a release with `helm test`.
