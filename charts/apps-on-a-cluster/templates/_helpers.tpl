{/* Generate paramters for the application from the values file */}}
{/* pass in the paramters to this templates */}}
{{- define "mychart.helmParamters" }}
{{- range . }}
- name: {{ .name }}
  value: {{ .value }}
{{- end }}
{{- end }}

{/* Generate namespace for the application */}}
{{- define "mychart.namespace" -}}
{{- if and .app.chartRepoUrl (hasPrefix "oci://" .app.chartRepoUrl) -}}
{{ .app.name | default .app.namespace | required "when using app-chart the app.name or app.namespace is required" }}
{{- else -}}
{{ .app.namespace | default .app.chart }}
{{- end -}}
{{- end -}}

{/* Generate a name for the app where the cluster name is not relevant */}}
{{- define "mychart.generate-name" -}}
{{- if .app.helmReleaseName -}}
{{ .app.helmReleaseName }}
{{- else if .app.name -}}
{{ .app.name }}
{{- else -}}
{{ .app.chart }}
{{- end -}}
{{- end -}}

{/* Generate ArgoCD Application Name, this includes the chart name and cluster name for sure */}}
{{- define "mychart.generate-argocd-app-name" -}}
{{- if .app.applicationName -}}
{{ .app.applicationName }}-{{ .Values.clusterName }}
{{- else if and .app.name .Values.appChartRepoUrl (eq .app.chartRepoUrl .Values.appChartRepoUrl) -}}
{{ .app.name }}-{{ .Values.clusterName }}
{{- else if and (.app.chart) (.app.name) -}}
{{ .app.chart }}-{{ .app.name }}-{{ .Values.clusterName }}
{{- else if .app.name -}}
{{ .app.name }}-{{ .Values.clusterName }}
{{- else -}}
{{ .app.chart }}-{{ .Values.clusterName }}
{{- end -}}
{{- end -}}

 /* Generate the root dir that should be used in helm-values */}}
{{- define "mychart.generate-helm-values-reference" -}}
{{- $valuesPath := trimAll "/" .Values.helmValuesPath -}}
{{- if .app.valuesPath -}}
{{- list $valuesPath (trimAll "/" .app.valuesPath) | compact | join "/" -}}
{{- else if and .Values.appChartRepoUrl (eq .app.chartRepoUrl .Values.appChartRepoUrl) -}}
{{- list $valuesPath "app-chart" .app.name | compact | join "/" -}}
{{- else if and .app.chartRepoUrl (hasPrefix "oci://" .app.chartRepoUrl) -}}
{{- list $valuesPath .app.name | compact | join "/" -}}
{{- else -}}
{{- list $valuesPath .app.chart | compact | join "/" -}}
{{- end -}}
{{- end -}}

{/* Generate helm release */}}
{{- define "mychart.helm-release-name" -}}
{{- include "mychart.generate-name" . -}}
{{- end -}}

{/* Generate ignore differences based on the chart */}}
{/* pass in the full context to this templates */}}
{{- define "mychart.ignoreDifferences" }}
{{- if eq .app.chart "metallb" }}
- group: apiextensions.k8s.io
  kind: CustomResourceDefinition
  name: bgppeers.metallb.io
  jsonPointers:
    - /spec/conversion/webhook/clientConfig/caBundle
- group: apiextensions.k8s.io
  kind: CustomResourceDefinition
  name: addresspools.metallb.io
  jsonPointers:
    - /spec/conversion/webhook/clientConfig/caBundle
{{- else if eq .app.chart "kubernetes-dashboard" }}
- kind: Secret
  name: kubernetes-dashboard-{{ .Values.clusterName }}-csrf
  jsonPointers:
    - /data/private.key
{{- else -}}

{{- end -}}
{{- end -}}

{{- define "utils.determineChartPath" }}
{{- if and .chartRepoUrl (hasPrefix "oci://" .chartRepoUrl) -}}
path: "."
{{- else if .chartRepoUrl -}}
chart: {{ .chart }}
{{- else -}}
path: charts/{{ .chart }}
{{- end -}}
{{- end -}}

{{- define "utils.argocd-config-management-plugin-selector" -}}
{{- if eq .app.cmp "argocd-vault-plugin-helm" }}
{{- $valuesRepo := required "helmValuesRepoUrl is required" .Values.helmValuesRepoUrl | trimPrefix "https://github.com/" | trimSuffix ".git" }}
plugin:
  name: argocd-vault-plugin-helm
  parameters:
    - name: values-files
      array: ["values.yaml"]
    - name: cluster-name
      string: {{ .Values.clusterName | default "" }}
    - name: helm-release-name
      string: {{ include "mychart.helm-release-name" . }}
    - name: external-values-files
      array:
        - github:{{ $valuesRepo }}::{{ include "mychart.generate-helm-values-reference" . }}/cluster-{{ .Values.clusterName }}.yaml
{{- else }}
helm:
  releaseName: {{ include "mychart.helm-release-name" . }}
  valueFiles:
    - values.yaml
    - $values/{{ include "mychart.generate-helm-values-reference" . }}/.common.yaml
    - $values/{{ include "mychart.generate-helm-values-reference" . }}/cluster-{{ .Values.clusterName }}.yaml
  ignoreMissingValueFiles: true
  parameters:
    - name: clusterName
      value: "{{ .Values.clusterName }}"
      {{- include "mychart.helmParamters" .app.parameters | indent 4 }}
{{- end -}}
{{- end -}}

{{- define "mychart.ApplicationTemplate" }}
{{- $chartRepo := .app.chartRepoUrl | default .Values.argocdManifestRepoUrl | required "set clusterApps[].chartRepoUrl or argocdManifestRepoUrl" }}
---
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: {{ include "mychart.generate-argocd-app-name" . }}
  namespace: argocd
spec:
  project: default
  {{- if .app.cmp }}
  source:
    {{ include "utils.determineChartPath" .app }}
    repoURL: {{ $chartRepo | quote }}
    targetRevision: {{ .app.targetRevision | default "main" | quote }}
    {{- include "utils.argocd-config-management-plugin-selector" . | indent 4 }}
  {{- else }}
  sources:
    - repoURL: {{ $chartRepo | quote }}
      {{ include "utils.determineChartPath" .app }}
      targetRevision: {{ .app.targetRevision | default "main" | quote }}
      {{- include "utils.argocd-config-management-plugin-selector" . | indent 6 }}
    - repoURL: {{ required "helmValuesRepoUrl is required" .Values.helmValuesRepoUrl | quote }}
      targetRevision: {{ .app.valueRevision | default "main" | quote }}
      ref: values
  {{- end }}
  syncPolicy:
    managedNamespaceMetadata:
      labels:
      annotations: # The annotations to set on the application namespace
    syncOptions:
      - ApplyOutOfSyncOnly=true
      - CreateNamespace=true
      - Prune=true
      {{- if .app.serverSideApply }}
      - ServerSideApply=true
      {{- end }}
  destination:
    name: "{{ .Values.clusterName }}"
    namespace: {{ include "mychart.namespace" . }}
  ignoreDifferences:
    {{- include "mychart.ignoreDifferences" . | indent 4 -}}
{{- end }}
