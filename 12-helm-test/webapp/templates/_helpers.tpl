{{/*
Name for every object in this release, for example demo-webapp.
Release name plus chart name, so two releases of this chart never collide.
Files that start with _ are not rendered. They only hold templates for the others to use.
*/}}
{{- define "webapp.fullname" -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
The labels a Deployment selects its pods with, and a Service selects them with too.
These must never change after install, because Kubernetes refuses to change a selector.
So they hold only the name and the release, never the version.
*/}}
{{- define "webapp.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Labels every object gets. Version and managed-by can change between releases,
so they sit outside the selector.
*/}}
{{- define "webapp.labels" -}}
{{ include "webapp.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}
