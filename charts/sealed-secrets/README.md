# Sealed Secrets

This chart wraps the upstream Sealed Secrets chart `2.22.0` (controller `0.41.2`). The controller reconciles encrypted `SealedSecret` resources into Kubernetes Secrets.

## Install from this repository

```sh
helm dependency update charts/sealed-secrets
helm upgrade --install sealed-secrets charts/sealed-secrets \
  --namespace sealed-secrets --create-namespace
```

Helm installs `sealedsecrets.bitnami.com` on first install. Apply upstream CRD changes explicitly when upgrading. If you manage the CRD separately, install with `--skip-crds`.

Fetch the controller's public certificate for use with `kubeseal`:

```sh
kubeseal --fetch-cert --controller-name sealed-secrets \
  --controller-namespace sealed-secrets > sealed-secrets.pem
```

## Values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `sealed-secrets.enabled` | bool | `true` | Include the upstream subchart. |
| `sealed-secrets.fullnameOverride` | string | `""` | Override the controller name. Pass the same name to `kubeseal --controller-name`. |

Put upstream overrides under `sealed-secrets`. See the [upstream chart documentation](https://github.com/bitnami/sealed-secrets/tree/helm-v2.22.0/helm/sealed-secrets) for all available values.
