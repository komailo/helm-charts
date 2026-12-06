# SOPS Secrets Operator

This chart wraps upstream chart `0.30.2` (operator `0.22.5`). The operator reconciles encrypted `SopsSecret` resources into Kubernetes Secrets.

## Install from this repository

```sh
helm dependency update charts/sops-secrets-operator
helm upgrade --install sops-secrets-operator charts/sops-secrets-operator \
  --namespace sops-secrets-operator --create-namespace
```

Helm installs the upstream `SopsSecret` CRD on first install. Manage CRD updates explicitly when upgrading the operator.

## Values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `sops-secrets-operator.enabled` | bool | `true` | Include the operator subchart. |
| `sops-secrets-operator.secretsAsFiles` | list | `[]` | Mount existing Kubernetes Secrets as files, for example an age identity. |
| `sops-secrets-operator.extraEnv` | list | `[]` | Add environment variables to the operator container. |

Put upstream values under `sops-secrets-operator` and configure the decryption credentials for your SOPS key provider. See the [upstream installation and credential setup](https://github.com/isindir/sops-secrets-operator/tree/0.22.5#operator-installation).
