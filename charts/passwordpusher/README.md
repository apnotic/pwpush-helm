# passwordpusher

Helm chart for [OSS Password Pusher](https://github.com/pglombardo/PasswordPusher).

Source: [apnotic/pwpush-helm](https://github.com/apnotic/pwpush-helm). Install steps, values overview, and upgrade notes live in the [repository README](https://github.com/apnotic/pwpush-helm#readme).

## Quickstart

Helm 3+. After go-live:

```bash
helm repo add pwpush https://apnotic.github.io/pwpush-helm
helm repo update

helm install my-passwordpusher pwpush/passwordpusher \
  --create-namespace \
  --namespace pwpush
```

From a git checkout of this repository:

```bash
helm install my-passwordpusher ./charts/passwordpusher \
  --create-namespace \
  --namespace pwpush
```

Port-forward:

```bash
kubectl port-forward --namespace pwpush svc/my-passwordpusher 5555:5100
```

Then open [http://localhost:5555](http://localhost:5555).

## Update notice channel

The chart default `image.tag` is `stable`. The pod gets `PWP__RELEASE_CHANNEL` derived from that tag (`stable` → `stable`, anything else → `latest`) so the admin update notice matches the image.

Override with `releaseChannel: latest` (or `stable`), or set `env.PWP__RELEASE_CHANNEL`, which always wins.

## Uninstall

```bash
helm uninstall my-passwordpusher --namespace pwpush
```
