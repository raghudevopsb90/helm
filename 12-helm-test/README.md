# 12: Chart tests with `helm test`

Lint checks the chart. A test checks the running release. `helm test` runs Pods that a chart marks as tests, and reports whether each one passed.

## The test

`templates/tests/test-connection.yaml` is a Pod with the annotation `helm.sh/hook: test`. Helm does not run it on install or upgrade. Only `helm test` runs it.

The Pod calls the Service by name, using the port from values:

```yaml
args:
  - "-qO-"
  - "http://{{ include "webapp.fullname" . }}:{{ .Values.servicePort }}"
```

`wget` exits `0` when the page downloads, and non-zero when it does not. That exit code is the test result.

The delete policy `hook-succeeded` removes a passing test Pod. A failed Pod stays, so you can read its logs.

## Render

Test Pods are excluded from `helm template` only when you ask. Check that it is there:

```bash
helm lint webapp
helm template demo webapp -n webapp | grep -c "helm.sh/hook\": test"
helm template demo webapp -n webapp --skip-tests | grep -c "kind: Pod"
```

The first count is `1`. The second is `0`, because `--skip-tests` removes it.

## Install and test

```bash
helm install demo webapp -n webapp --create-namespace
kubectl -n webapp rollout status deploy/demo-webapp
helm test demo -n webapp
```

`helm test` prints `Phase: Succeeded`. The test Pod is removed after it passes.

## See a failing test

Stop the app, then run the test again. The Service has no endpoints, so the request fails:

```bash
kubectl -n webapp scale deploy demo-webapp --replicas=0
helm test demo -n webapp
kubectl -n webapp get pods -l app.kubernetes.io/component=test
kubectl -n webapp logs demo-webapp-test-connection
```

Scale the app back and the test passes again:

```bash
kubectl -n webapp scale deploy demo-webapp --replicas=1
kubectl -n webapp rollout status deploy/demo-webapp
helm test demo -n webapp
```

## Clean up

```bash
helm uninstall demo -n webapp
kubectl delete namespace webapp
```

## Next

Topic 13 adds a second chart as a dependency.
