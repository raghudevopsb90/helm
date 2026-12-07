# 08: Control flow

Templates can make decisions and repeat things. This topic covers the four tools for that, and how whitespace is controlled.

The chart is `webapp`. It reads `env`, `resources` and `metrics` from values.

## `if` and `else`

`metrics.enabled` decides whether the Pod gets scrape annotations:

```yaml
{{- if .Values.metrics.enabled }}
annotations:
  prometheus.io/scrape: "true"
{{- else }}
# metrics are off
{{- end }}
```

Render both ways:

```bash
helm template demo webapp -n webapp | grep -c "prometheus.io"
helm template demo webapp -n webapp --set metrics.enabled=true | grep -c "prometheus.io"
```

The counts are `0` and `2`.

## `with`

`with` runs a block only when the value is set and not empty. Inside the block, `.` is the value you named:

```yaml
{{- with .Values.env }}
env:
  {{- range $name, $value := . }}
```

Set `env` to empty and the whole `env:` block disappears:

```bash
helm template demo webapp -n webapp --set env=null | grep -c "env:"
```

## `range`

`range` loops. Over a map, you get a key and a value. Over a list, you get an index and an item:

```yaml
{{- range $name, $value := . }}
- name: {{ $name }}
  value: {{ $value | quote }}
{{- end }}
```

Add a variable and it appears in the output:

```bash
helm template demo webapp -n webapp --set env.LOG_LEVEL=debug | grep -A1 "name: LOG_LEVEL"
```

## Variables

`$port := .Values.containerPort` at the top of the file names a value once. It is used twice below it. A variable exists only in the file where it was declared, and `$` is the root scope. Inside a `range`, `.` changes, so use `$` for the top-level values.

## Whitespace control

`{{-` removes the whitespace before the tag. `-}}` removes it after. Without them, templates leave blank lines, and a blank line in the wrong place can break YAML.

```yaml
          {{- with .Values.resources }}
          resources:
```

Without the leading `-`, you get an empty line before `resources:`. That is valid YAML here, but noisy, and in other places it is not valid.

## Remove the resources block

`with` skips it when `resources` is null:

```bash
helm template demo webapp -n webapp --set resources=null | grep -c "resources:"
```

The count is `0`.

## Next

Topic 09 moves repeated snippets into a helper file.
