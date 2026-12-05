# pwpush-helm

Official Helm charts for deploying [OSS Password Pusher](https://github.com/pglombardo/PasswordPusher) on Kubernetes.

This repository holds the `passwordpusher` chart that previously lived at `containers/helm` in the application repo. Chart name and SemVer continue from that source: the last in-tree release was **0.5.3**; the first release from this repo is **0.5.4**.

The application itself stays in [pglombardo/PasswordPusher](https://github.com/pglombardo/PasswordPusher). Docs: [docs.pwpush.com](https://docs.pwpush.com).

## Install

Requires Helm 3.

### Helm repository (after go-live)

Once this repository is public and GitHub Pages is serving `gh-pages`:

```bash
helm repo add pwpush https://apnotic.github.io/pwpush-helm
helm repo update

helm install my-passwordpusher pwpush/passwordpusher \
  --create-namespace \
  --namespace pwpush
```

### OCI (after go-live)

```bash
helm install my-passwordpusher oci://ghcr.io/apnotic/charts/passwordpusher \
  --version 0.5.4 \
  --create-namespace \
  --namespace pwpush
```

### From this git checkout (works now)

```bash
helm install my-passwordpusher ./charts/passwordpusher \
  --create-namespace \
  --namespace pwpush
```

Port-forward to confirm the app is up:

```bash
kubectl port-forward --namespace pwpush svc/my-passwordpusher 5555:5100
```

Then open [http://localhost:5555](http://localhost:5555).

The chart deploys a Deployment and Service (port 5100), plus optional Ingress and a private metrics Service. It does **not** bundle PostgreSQL. Add your own database, encryption Secret, and storage.

## Values overview

| Key | Default | Purpose |
| --- | --- | --- |
| `replicaCount` | `1` | Pod replicas. Keep at 1 unless you use a shared `DATABASE_URL` (not SQLite). |
| `image.repository` | `docker.io/pglombardo/pwpush` | Application image |
| `image.tag` | `stable` | Image tag. Prefer `stable` or a `vX.Y.Z` pin. |
| `image.pullPolicy` | `Always` | Image pull policy |
| `encKeys.existingSecret` | `pwpush-keys` | Optional Secret with `PWPUSH_MASTER_KEY` and `SECRET_KEY_BASE` (mounted via `envFrom`) |
| `releaseChannel` | `""` | Admin update notice channel. Empty derives from `image.tag` (`stable` → `stable`, anything else → `latest`). |
| `env` | `{}` | Extra environment variables (`PWP__...`, `DATABASE_URL`, …). `env.PWP__RELEASE_CHANNEL` always wins over `releaseChannel`. |
| `metrics.enabled` | `false` | Private ClusterIP Service for Prometheus `/metrics` on port 9394 |
| `metrics.scrapeAnnotations` | `true` | Standard `prometheus.io/*` pod annotations when metrics are enabled |
| `service.type` | `ClusterIP` | Application Service |
| `service.port` | `5100` | Application port |
| `ingress.enabled` | `false` | Optional Ingress |
| `volumes` / `volumeMounts` | `[]` | Persist SQLite and local uploads at `/opt/PasswordPusher/storage`. Do not mount over `/opt/PasswordPusher/db`. |
| `resources` | `{}` | CPU/memory requests and limits |

Full defaults: [`charts/passwordpusher/values.yaml`](charts/passwordpusher/values.yaml). Configuration reference: [docs.pwpush.com/docs/self-hosted-configuration](https://docs.pwpush.com/docs/self-hosted-configuration/).

### Encryption keys

```bash
kubectl create namespace pwpush

kubectl create secret generic pwpush-keys \
  --namespace pwpush \
  --from-literal=PWPUSH_MASTER_KEY='your-master-key' \
  --from-literal=SECRET_KEY_BASE='your-secret-key-base'
```

Keep these values. Losing `PWPUSH_MASTER_KEY` means existing push payloads cannot be decrypted.

### Example values

```yaml
image:
  repository: docker.io/pglombardo/pwpush
  tag: "stable"
  pullPolicy: IfNotPresent

encKeys:
  existingSecret: pwpush-keys

env:
  PWP__ALLOW_ANONYMOUS: "true"
  PWP__LOG_TO_STDOUT: "true"
  # DATABASE_URL: postgres://user:pass@postgres:5432/pwpush

ingress:
  enabled: true
  className: nginx
  hosts:
    - host: pwpush.example.com
      paths:
        - path: /
          pathType: Prefix
```

```bash
helm upgrade --install my-passwordpusher pwpush/passwordpusher \
  --namespace pwpush \
  --create-namespace \
  -f values.yaml
```

## Uninstall

```bash
helm uninstall my-passwordpusher --namespace pwpush
```

Secrets and PVCs are not removed automatically.

## Upgrade notes

- **From `containers/helm` in PasswordPusher:** same chart name (`passwordpusher`) and SemVer line. Point Helm at this repository (or install from a checkout of `charts/passwordpusher`). Existing releases can `helm upgrade` in place; resource names from the templates are unchanged.
- **0.5.3 → 0.5.4:** packaging and source location only. Default values and templates match 0.5.3.
- **0.5.2+:** `metrics.enabled` adds a dedicated metrics Service; probes use `/up`.
- **SQLite:** do not set `replicaCount` above 1. Persist data at `/opt/PasswordPusher/storage`, never `/opt/PasswordPusher/db`.
- **Image tags:** `stable` is the chart default. Set `releaseChannel` or `env.PWP__RELEASE_CHANNEL` if you pin a different tag and still want the admin update notice to match.

There was no published Helm repo `index.yaml` in the OSS project (users cloned `containers/helm` and installed from disk). After go-live, `https://apnotic.github.io/pwpush-helm` is the `helm repo add` URL. See [CHANGELOG.md](CHANGELOG.md).

## Develop

```bash
make lint      # helm lint
make template  # helm template (default values + metrics/ingress)
make ct-lint   # chart-testing (if `ct` is installed)
```

CI runs the same lint and template checks on pull requests. Chart versions are published from `master` by chart-releaser once the repository is public and GitHub Pages is enabled on the `gh-pages` branch.

## License

Apache License 2.0. See [LICENSE](LICENSE).
