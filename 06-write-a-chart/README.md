# 06: Anatomy of a chart

Every chart in this course is a folder with the same parts. This topic builds the smallest useful one, `webapp`.

```
webapp/
├── Chart.yaml        # name, version, appVersion: the chart's metadata
├── values.yaml       # the defaults. Every setting a user can override
└── templates/        # YAML with {{ }} placeholders. Helm fills them in
    ├── deployment.yaml
    └── service.yaml
```

## Chart.yaml

Two versions, and they mean different things:

- `version` is the **chart** version. Bump it when the templates change. Helm uses it to name the package.
- `appVersion` is the **app** version, the nginx this chart ships. Helm shows it, but it does not pick the image. The image comes from `values.yaml`.

## Values

`values.yaml` is the public interface of the chart. Anything a user should change belongs there, and nothing else should be hard-coded in a template.

## Templates

Anything in `{{ }}` is a Go template expression.

- `{{ .Values.replicaCount }}` reads `replicaCount` from the values.
- `{{ .Release.Name }}` is the release name, for example `demo`.
- `{{ .Chart.Name }}` is the name from `Chart.yaml`.

So `{{ .Release.Name }}-webapp` becomes `demo-webapp`. Release names make the objects unique, so two releases of this chart never collide.

## Lint

Lint catches the mistakes that would stop an install: bad YAML, a missing field, a wrong `apiVersion`.

```bash
helm lint webapp
```

## Render

```bash
helm template demo webapp -n webapp | head -40
```

If any `{{` is left in the output, a template did not run. Check the rendered text, not just the source.

## Next

Topic 07 adds template functions: defaults, quoting, required values, and YAML blocks.
