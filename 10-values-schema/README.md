# 10: Values schema

Templates fail in confusing ways when a value has the wrong type. A `replicaCount` of `"three"` gives a Deployment that Kubernetes rejects, with a message that points at the YAML, not at the value.

`values.schema.json` checks the values before anything renders. It is a JSON Schema file in the chart root.

## The schema

`webapp/values.schema.json` says:

- `replicaCount` is an integer, at least `1`.
- `image.repository` is a non-empty string, and `image.tag` is a string.
- Ports are integers from 1 to 65535.
- `env` is a map of strings.

Helm reads it on `lint`, `template`, `install` and `upgrade`.

## Good input

```bash
helm lint webapp
helm template demo webapp -n webapp --set replicaCount=2 | grep "replicas:"
```

## Bad input

A value out of range stops the render, and the error names the key:

```bash
helm template demo webapp -n webapp --set replicaCount=0 2>&1 | tail -2
```

The message names `/replicaCount` and says it must be at least `1`.

A wrong type does the same:

```bash
helm template demo webapp -n webapp --set containerPort=abc 2>&1 | tail -2
```

## Why `--set-string` matters here

`--set` guesses types. `--set image.tag=1.28` may arrive as a number, and the schema wants a string. Use `--set-string` for values that look like numbers, as topic 03 covered:

```bash
helm template demo webapp -n webapp --set-string image.tag=1.28 | grep "image:"
```

## What the schema does not do

It checks shape and types, not meaning. It cannot tell that `servicePort` must match the container's port. For that, use `required`, `fail` or a test (topic 12).

## Next

Topic 11 adds a hook: a Job that runs before the release.
