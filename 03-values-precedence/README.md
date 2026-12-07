# 03: Values and precedence

## Where a value comes from

Helm builds the final values from several sources. Later sources win:

1. The chart's `values.yaml`
2. Each `-f` file, left to right
3. Each `--set`, `--set-string` and `--set-file` flag, left to right

Maps are merged key by key. A file that sets `ui.color` does not erase `ui.message`. Only the keys you write change.

## Read the defaults

```bash
helm show values podinfo/podinfo | sed -n '/^ui:/,/^$/p'
```

## A values file

`values/ui.yaml` sets two keys. Everything else keeps its default.

```bash
cat values/ui.yaml
helm template demo podinfo/podinfo --version 6.17.0 -n podinfo -f values/ui.yaml \
  | grep -A1 "PODINFO_UI_MESSAGE"
```

The `replicaCount` in the file wins over the chart default. The render above shows the merged result, without installing anything.

## Two files, later wins

Put a second file after the first. Any key in both takes the value from the second:

```bash
helm template demo podinfo/podinfo --version 6.17.0 -n podinfo \
  -f values/ui.yaml -f values/override.yaml | grep -A1 "PODINFO_UI_MESSAGE"
```

## `--set` beats files

`--set` takes one `key=value`. Nested keys use dots:

```bash
helm template demo podinfo/podinfo --version 6.17.0 -n podinfo \
  -f values/ui.yaml --set ui.message="from --set" | grep -A1 "PODINFO_UI_MESSAGE"
```

The output shows `from --set`, even though the file says something else.

## Types: `--set` versus `--set-string`

`--set` guesses the type. `1.28` becomes a number, and `"007"` becomes `7`. Use `--set-string` when a value must stay a string, such as an image tag that looks like a number:

```bash
helm template demo podinfo/podinfo --version 6.17.0 -n podinfo --set-string image.tag=6.17.0 | grep "image:"
```

## Values from a file

`--set-file` reads the value from a file. Useful for a certificate or a config blob:

```bash
echo "hello from a file" > message.txt
helm template demo podinfo/podinfo --version 6.17.0 -n podinfo --set-file ui.message=message.txt | grep -A1 "PODINFO_UI_MESSAGE"
```

## See what a release used

Once a release exists, `helm get values` shows what it was installed with. Install one from the values file, then read it back. `--all` adds every default:

```bash
helm install values-demo podinfo/podinfo --version 6.17.0 -n podinfo --create-namespace -f values/ui.yaml
helm get values values-demo -n podinfo
helm get values values-demo -n podinfo --all | head -30
```

## Clean up

```bash
kubectl delete namespace podinfo
```

## Next

Topic 04 changes a running release and looks at its history.
