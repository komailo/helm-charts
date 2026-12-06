{{/* Naming and labels adapted from Cloudflare's cloudflare-tunnel-remote 0.1.2. */}}
{{- define "cloudflare-tunnel-remote.name" -}}
{{- $config := index .Values "cloudflare-tunnel-remote" -}}
{{- default "cloudflare-tunnel-remote" $config.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "cloudflare-tunnel-remote.fullname" -}}
{{- $config := index .Values "cloudflare-tunnel-remote" -}}
{{- if $config.fullnameOverride -}}
{{- $config.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default "cloudflare-tunnel-remote" $config.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- define "cloudflare-tunnel-remote.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
app.kubernetes.io/name: {{ include "cloudflare-tunnel-remote.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}
