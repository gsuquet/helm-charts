{{- define "workload.image" -}}
{{- $image := .image -}}
{{- $repository := required (printf "%s: image.repository is required for container %s" .root.Chart.Name .name) $image.repository -}}
{{- if not (or $image.tag $image.digest) -}}
{{- fail (printf "%s: image.tag or image.digest is required for container %s" .root.Chart.Name .name) -}}
{{- end -}}
{{- $repository -}}
{{- with $image.tag }}:{{ . }}{{ end -}}
{{- with $image.digest }}@{{ . }}{{ end -}}
{{- end -}}

{{- define "workload.env" -}}
{{- range $name, $value := . }}
- name: {{ $name }}
  {{- if kindIs "map" $value }}
  valueFrom:
    {{- toYaml $value | nindent 4 }}
  {{- else }}
  value: {{ $value | quote }}
  {{- end }}
{{- end }}
{{- end -}}

{{- define "workload.container" -}}
{{- $container := .container -}}
name: {{ .name }}
image: {{ include "workload.image" (dict "root" .root "name" .name "image" $container.image) }}
imagePullPolicy: {{ $container.image.pullPolicy | default .root.Values.image.pullPolicy }}
{{- with $container.command }}
command:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with $container.args }}
args:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with $container.env }}
env:
  {{- include "workload.env" . | trim | nindent 2 }}
{{- end }}
{{- with $container.envFrom }}
envFrom:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with $container.volumeMounts }}
volumeMounts:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with $container.resources | default .root.Values.resources }}
resources:
  {{- toYaml . | nindent 2 }}
{{- end }}
securityContext:
  {{- mergeOverwrite (deepCopy .root.Values.securityContext) ($container.securityContext | default dict) | toYaml | nindent 2 }}
{{- end -}}

{{- define "workload.probes" -}}
{{- $root := . -}}
{{- range $kind := list "startup" "liveness" "readiness" }}
{{- $probe := index $root.Values.probes $kind }}
{{- if $probe.enabled }}
{{- $settings := omit $probe "enabled" }}
{{- if not (or $probe.httpGet $probe.tcpSocket $probe.exec $probe.grpc) }}
{{- $_ := set $settings "tcpSocket" (dict "port" (include "workload.primaryPort" $root)) }}
{{- end }}
{{ $kind }}Probe:
  {{- toYaml $settings | nindent 2 }}
{{- end }}
{{- end }}
{{- end -}}
