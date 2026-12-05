# Changelog

All notable changes to the `passwordpusher` Helm chart. Versions follow [Semantic Versioning](https://semver.org/).

Application source: [pglombardo/PasswordPusher](https://github.com/pglombardo/PasswordPusher). Chart source before 0.5.4 lived at `containers/helm` in that repository.

## [0.5.5] - 2026-12-06

### Added

- `strategy`: the Deployment's update strategy (default empty, i.e. RollingUpdate as before). Set `type: Recreate` when SQLite storage sits on a ReadWriteOnce volume, where a rolling update cannot attach the volume to the new pod on another node.

## [0.5.4] - 2026-12-05

### Changed

- Chart source moved to [apnotic/pwpush-helm](https://github.com/apnotic/pwpush-helm) (`charts/passwordpusher`). First release from the dedicated charts repository.
- Default values and templates are unchanged from 0.5.3.

## [0.5.3] - 2026-11-28

- Admin update notices follow the `latest` or `stable` channel (`releaseChannel`, `image.tag`, or `env.PWP__RELEASE_CHANNEL`).

## [0.5.2] - 2026-10-16

- Prometheus metrics: `metrics.enabled`, dedicated ClusterIP Service, scrape annotations.
- Liveness and readiness probes use `/up`.

## [0.5.1] - 2026-10-16

- Revert of the 0.5.0 Prometheus wiring (superseded by 0.5.2).

## [0.5.0] - 2026-10-16

- Initial Prometheus observability wiring (see 0.5.2).

## [0.4.2] - 2026-09-02

- Warn against mounting volumes over `/opt/PasswordPusher/db`.

## [0.4.1] - 2026-03-18

- Persistent volumes and existing Secret for encryption keys.

## [0.4.0] - 2026-03-11

- Default image tag `release` → `stable`. `appVersion` 2.0.1.

## [0.3.1] - 2026-02-18

- Chart name set to `passwordpusher`.

## [0.3.0] - 2026-02-15

- Ingress support and related chart updates.

## [0.2.0] - 2024-06-14

- Helm lint CI added in the application repository.

## [0.1.0] - 2023-03-12

- Initial chart: Deployment and Service.
