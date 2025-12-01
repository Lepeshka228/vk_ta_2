{{/* Helper template functions for the chart */}}
{{- define "clickhouse-single.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "clickhouse-single.fullname" -}}
{{- printf "%s-%s" (default .Chart.Name .Values.nameOverride) .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- /*
Build a minimal users XML for ClickHouse using .Values.users map.
Each user will have a password set as plaintext (for demonstration).
In production, prefer hashed passwords and stronger user definitions.
*/ -}}
{{- define "clickhouse-single.users_xml" -}}
{{- $users := .Values.users -}}
{{- range $name, $pass := $users -}}
<user>
  <name>{{ $name }}</name>
  <password>{{ $pass }}</password>
  <networks>
    <ip>::/0</ip>
  </networks>
  <profile>default</profile>
  <quota>default</quota>
</user>
{{- end -}}
{{- end -}}
