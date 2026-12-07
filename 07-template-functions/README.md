# 07: Template functions

Functions turn values into the exact text a manifest needs. They are the `|` pipes and the names after them.

This topic changes the chart from topic 06 in `webapp/templates/deployment.yaml`. The chart now reads `env` and `resources` from `values.yaml`.

## The functions in this chart

**`default`**: use the value on the right when the left one is empty. The image tag falls back to `appVersion`:

```yaml
image: "...:{{ .Values.image.tag | default .Chart.AppVersion }}"
```

**`required`**: stop the render with a message when a value is missing. Use it for values the chart cannot guess:

```yaml
image: "{{ required "image.repository is required" .Values.image.repository }}:..."
```

**`quote`**: always write a string. YAML reads `yes`, `on` and `1.0` as non-strings unless they are quoted:

```yaml
value: {{ .Values.env.APP_COLOR | quote }}
```

**`upper`**: change case. Other common ones are `lower`, `trim` and `trunc`.

**`toYaml | nindent`**: turn a map into YAML and indent it. This is how the whole `resources` block comes from values, with no copy in the template:

```yaml
resources:
  {{- toYaml .Values.resources | nindent 12 }}
```

`nindent 12` adds a newline and twelve spaces to every line.

## Render

```bash
helm lint webapp
helm template demo webapp -n webapp --show-only templates/deployment.yaml | sed -n '/containers:/,$p'
```

Check each function did its job. The tag is `nginx:1.29` because `default` took the app version. `LOG_LEVEL` is uppercased.

Override the tag to empty and check `default` again:

```bash
helm template demo webapp -n webapp --set image.tag="" | grep "image:"
```

Remove the repository and `required` stops the render:

```bash
helm template demo webapp -n webapp --set image.repository="" 2>&1 | tail -1
```

The last line shows `image.repository is required`.

## Next

Topic 08 adds control flow: `with`, `range`, `if`, and variables.
