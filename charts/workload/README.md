# workload

One app with its Deployment, Service, PersistentVolumeClaims, ConfigMaps, NetworkPolicy and HTTPRoute.
[`values.schema.json`](values.schema.json) describes every value, and an unknown value is an error.

## Use it in an umbrella chart

List it once per app, each under an alias:

```yaml
dependencies:
  - name: workload
    alias: web
    version: 0.1.0
    repository: oci://ghcr.io/gsuquet/charts
  - name: workload
    alias: worker
    version: 0.1.0
    repository: oci://ghcr.io/gsuquet/charts
```

Set the values of each app under its alias, and add other manifests in the `templates/` of the umbrella chart:

```yaml
web:
  image:
    repository: ghcr.io/example/web
    tag: 1.2.3
  ports:
    http:
      containerPort: 8080
  persistence:
    data:
      size: 1Gi
  volumes:
    tmp:
      emptyDir: {}
  volumeMounts:
    - name: data
      mountPath: /data
    - name: tmp
      mountPath: /tmp
  networkPolicy:
    ingress:
      - from:
          - podSelector:
              matchLabels:
                app.kubernetes.io/name: worker
        ports:
          - port: http
worker:
  image:
    repository: ghcr.io/example/worker
    tag: 1.2.3
  probes:
    startup:
      enabled: false
    liveness:
      enabled: false
    readiness:
      exec:
        command:
          - /worker
          - ready
```

The objects of an app are named `<release>-<alias>`, or `<release>` when both are equal, and its pods carry
`app.kubernetes.io/name: <alias>` and `app.kubernetes.io/instance: <release>`. Use the same chart version for every
alias, because Helm shares the template helpers of a release.

## Defaults to know

| Default | How to change it |
|---|---|
| The pod runs as user and group 65532 with every capability dropped, as `restricted` Pod Security requires. | Set `podSecurityContext.runAsUser`, `runAsGroup` and `fsGroup` to the user the image expects. |
| The root filesystem is read-only. | Mount an `emptyDir` from `volumes` where the app writes, or set `securityContext.readOnlyRootFilesystem: false`. |
| The NetworkPolicy denies all traffic but DNS queries. | List what the app needs in `networkPolicy.ingress` and `egress`, the traffic of the Gateway included. |
| Each probe opens a TCP connection to the only port. | Set `httpGet`, `exec` or `grpc` on the probe, `primaryPort` when there are several ports, or `enabled: false`. |
| `strategy` is `Recreate` with a persistent volume, so two pods never share it, else `RollingUpdate`. | Set `strategy`. |
| Helm and Argo CD keep a claim whose app is removed. | Set `persistence.<name>.retain: false`. |

An init container takes the same `image`, `command`, `args`, `env` and `volumeMounts` values as the app. It can fill
an `emptyDir` that the app then mounts, to change the owner and mode of files that come from a Secret.
