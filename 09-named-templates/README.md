# 09: Named templates and `_helpers.tpl`

## The problem

Every object in the chart needs the same name and labels. Typed out in each file, one change means editing many copies, and one missed copy breaks the Service. A Deployment and its Service must agree on the selector, or the Service finds no pods.

Helm fixes that with **named templates**. Define a snippet once, give it a name, and call it with `include`.

## The helper file

`templates/_helpers.tpl` defines three templates:

- `webapp.fullname`: the object name, the release name plus the chart name. `demo` gives `demo-webapp`.
- `webapp.selectorLabels`: the two labels that pods and Services match on.
- `webapp.labels`: every label an object gets. It includes the selector labels, plus the version and managed-by labels.

The file name starts with `_`, so Helm does not render it as an object. It only makes the definitions available.

## Why the selector labels are separate

A Deployment's `spec.selector` cannot change after creation. If the selector included the version label, the next chart version would change it, and Kubernetes would reject the upgrade. So the selector holds only the labels that never change. Everything else goes on the objects.

## `include` and `nindent`

`include "webapp.labels" .` inserts the helper's text. The `.` passes the current scope, so the helper can read `.Release` and `.Chart`. Labels run over several lines, so `nindent` indents them:

```yaml
  labels:
    {{- include "webapp.labels" . | nindent 4 }}
```

## Render and check

```bash
helm lint webapp
helm template demo webapp -n webapp | grep -n "app.kubernetes.io"
helm template demo webapp -n webapp | grep -n "name: demo-webapp"
```

## Install and check the selector

This is the one place the topic needs a cluster. Wait for the rollout before you check the endpoints, because a Pod that is not ready is left out of them:

```bash
helm install demo webapp -n webapp --create-namespace
kubectl -n webapp rollout status deploy/demo-webapp
kubectl -n webapp get endpoints demo-webapp
kubectl -n webapp get deploy demo-webapp -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
```

The endpoints list shows a Pod IP, so the Service found the Pod. The selector has only the name and instance labels.

## Upgrade without breaking the selector

```bash
helm upgrade demo webapp -n webapp --set-string image.tag=1.28
kubectl -n webapp rollout status deploy/demo-webapp
kubectl -n webapp get deploy demo-webapp -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
```

The version label changes. The selector does not, so the upgrade goes through.

## Clean up

```bash
kubectl delete namespace webapp
```

## Next

Topic 10 checks the values a user passes in, before the templates run.
