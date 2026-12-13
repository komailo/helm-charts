{{/*
Render SealedSecrets from the secrets list, using releaseNamespace for entries
that omit namespace. Callers can supply the same entries as the chart values.
*/}}
{{- define "sealed-secrets-manager.render" -}}
{{- if not (kindIs "slice" .secrets) -}}
  {{- fail "sealed-secrets-manager: secrets must be a list of entries with name and encryptedData fields" -}}
{{- end -}}

{{- if or (not (kindIs "string" .releaseNamespace)) (empty .releaseNamespace) -}}
  {{- fail "sealed-secrets-manager: releaseNamespace must be a non-empty string" -}}
{{- end -}}

{{- $seen := dict -}}
{{- range $index, $entry := .secrets -}}
  {{- if not (kindIs "map" $entry) -}}
    {{- fail (printf "sealed-secrets-manager: secrets[%d] must be an object" $index) -}}
  {{- end -}}
  {{- if or (not (kindIs "string" $entry.name)) (empty $entry.name) -}}
    {{- fail (printf "sealed-secrets-manager: secrets[%d].name must be a non-empty string" $index) -}}
  {{- end -}}
  {{- $namespace := $.releaseNamespace -}}
  {{- if hasKey $entry "namespace" -}}
    {{- if or (not (kindIs "string" $entry.namespace)) (empty $entry.namespace) -}}
      {{- fail (printf "sealed-secrets-manager: Secret %q namespace must be a non-empty string" $entry.name) -}}
    {{- end -}}
    {{- $namespace = $entry.namespace -}}
  {{- end -}}
  {{- $identity := printf "%s/%s" $namespace $entry.name -}}
  {{- if hasKey $seen $identity -}}
    {{- fail (printf "sealed-secrets-manager: duplicate Secret %q" $identity) -}}
  {{- end -}}
  {{- $_ := set $seen $identity true -}}
  {{- range $key := keys $entry | sortAlpha -}}
    {{- if not (has $key (list "name" "namespace" "encryptedData" "labels" "annotations" "template")) -}}
      {{- fail (printf "sealed-secrets-manager: Secret %q has unknown field %q" $identity $key) -}}
    {{- end -}}
  {{- end -}}
  {{- range $key := list "labels" "annotations" "template" -}}
    {{- if and (hasKey $entry $key) (not (kindIs "map" (index $entry $key))) -}}
      {{- fail (printf "sealed-secrets-manager: Secret %q %s must be a map" $identity $key) -}}
    {{- end -}}
  {{- end -}}
  {{- if or (not (kindIs "map" $entry.encryptedData)) (empty $entry.encryptedData) -}}
    {{- fail (printf "sealed-secrets-manager: Secret %q encryptedData must be a non-empty map" $identity) -}}
  {{- end }}
---
apiVersion: bitnami.com/v1alpha1
kind: SealedSecret
metadata:
  name: {{ $entry.name | quote }}
  namespace: {{ $namespace | quote }}
  {{- with $entry.labels }}
  labels:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with $entry.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  encryptedData:
    {{- range $key, $ciphertext := $entry.encryptedData }}
    {{- if or (not (kindIs "string" $ciphertext)) (empty $ciphertext) -}}
      {{- fail (printf "sealed-secrets-manager: Secret %q key %q must contain a non-empty ciphertext string" $identity $key) -}}
    {{- end }}
    {{ $key | quote }}: {{ $ciphertext | quote }}
    {{- end }}
  {{- with $entry.template }}
  template:
    {{- toYaml . | nindent 4 }}
  {{- end }}
{{- end }}
{{- end -}}
