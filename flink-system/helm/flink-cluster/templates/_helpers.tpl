{{- define "flink-cluster.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "flink-cluster.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{- define "flink-cluster.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
app.kubernetes.io/name: {{ include "flink-cluster.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/* Flink REST service created by the operator for the session cluster. */}}
{{- define "flink-cluster.restService" -}}
{{- printf "%s-rest" (include "flink-cluster.fullname" .) }}
{{- end }}

{{/* .Values.configs rendered through tpl, as YAML (shared by the cluster and the SQL Gateway). */}}
{{- define "flink-cluster.configs" -}}
{{- $out := dict }}
{{- range $k, $v := .Values.configs }}
{{- $_ := set $out $k (tpl ($v | toString) $) }}
{{- end }}
{{- toYaml $out }}
{{- end }}
