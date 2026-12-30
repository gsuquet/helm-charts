{{- define "workload.volumes" -}}
{{- $root := . -}}
{{- $volumes := dict -}}
{{- $sources := list -}}
{{- range $name, $_ := .Values.persistence -}}
{{- $sources = append $sources (dict "name" $name "source" (dict "persistentVolumeClaim" (dict "claimName" (printf "%s-%s" (include "workload.fullname" $root) $name)))) -}}
{{- end -}}
{{- range $name, $_ := .Values.configMaps -}}
{{- $sources = append $sources (dict "name" $name "source" (dict "configMap" (dict "name" (printf "%s-%s" (include "workload.fullname" $root) $name)))) -}}
{{- end -}}
{{- range $name, $source := .Values.volumes -}}
{{- $sources = append $sources (dict "name" $name "source" $source) -}}
{{- end -}}
{{- range $sources -}}
{{- if hasKey $volumes .name -}}
{{- fail (printf "%s: the volume %q is declared twice among persistence, configMaps and volumes" $root.Chart.Name .name) -}}
{{- end -}}
{{- $_ := set $volumes .name .source }}
- {{ merge (dict "name" .name) .source | toYaml | nindent 2 | trim }}
{{- end -}}
{{- end -}}

{{- define "workload.strategy" -}}
{{- if .Values.strategy -}}
{{- toYaml .Values.strategy -}}
{{- else if .Values.persistence -}}
type: Recreate
{{- else -}}
type: RollingUpdate
rollingUpdate:
  maxSurge: 25%
  maxUnavailable: 25%
{{- end -}}
{{- end -}}
