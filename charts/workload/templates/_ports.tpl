{{- define "workload.primaryPort" -}}
{{- $names := keys (.Values.ports | default dict) | sortAlpha -}}
{{- if .Values.primaryPort -}}
{{- if not (has .Values.primaryPort $names) -}}
{{- fail (printf "%s: primaryPort %q is not one of ports" .Chart.Name .Values.primaryPort) -}}
{{- end -}}
{{- .Values.primaryPort -}}
{{- else if eq (len $names) 1 -}}
{{- first $names -}}
{{- else -}}
{{- fail (printf "%s: probes and httpRoute target one port by default: declare exactly one in ports, name it in primaryPort, or set the probe handlers and the route backendRefs" .Chart.Name) -}}
{{- end -}}
{{- end -}}

{{- define "workload.servicePort" -}}
{{- .servicePort | default .containerPort -}}
{{- end -}}
