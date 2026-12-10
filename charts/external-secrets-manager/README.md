# External Secrets Manager

This chart allows parent charts to create ExternalSecret and SopsSecret resources.

## Configuration & Feature Flags

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `globals.secretStoreRefKind` | string | `ClusterSecretStore` | Default SecretStore kind |
| `globals.secretStoreRefName` | string | `aws-ssm-parameter-store-default` | Default SecretStore name |
| `globals.refreshInterval` | string | `24h` | Default interval to refresh secrets |
| `SimpleSecrets[].name` | string | `""` | Name of the ExternalSecret and target Secret |
| `SimpleSecrets[].namespace` | string | `""` | Target namespace (defaults to release namespace) |
| `SimpleSecrets[].targetName` | string | `""` | Target Secret name (defaults to `name`) |
| `SimpleSecrets[].dataSecretKey` | string | `""` | Key in the Kubernetes Secret |
| `SimpleSecrets[].remoteRefKey` | string | `""` | Key/path in the remote secret store |
| `SimpleSecrets[].type` | string | `""` | (Optional) Kubernetes Secret type (e.g. `kubernetes.io/dockerconfigjson`). Omitted if not defined. |
| `SubPathSecrets[].name` | string | `""` | Name of the ExternalSecret and target Secret |
| `SubPathSecrets[].remoteRefKey` | string | `""` | Path in remote store to search recursively |
| `SubPathSecrets[].type` | string | `""` | (Optional) Kubernetes Secret type. Omitted if not defined. |
| `JsonSecrets[].name` | string | `""` | Name of the ExternalSecret and target Secret |
| `JsonSecrets[].remoteRefKey` | string | `""` | Key in remote store containing JSON object |
| `JsonSecrets[].type` | string | `""` | (Optional) Kubernetes Secret type. Omitted if not defined. |
| `SopsSecrets` | map | `{}` | SOPS-encrypted secrets keyed by SopsSecret resource name |
| `SopsSecrets.<name>.stringData` | map of strings | Required | Secret keys and their SOPS-encrypted values |
| `SopsSecrets.<name>.sops` | map | Required | Complete SOPS encryption metadata for this entry |
| `SopsSecrets.<name>.namespace` | string | Release namespace | Namespace of the SopsSecret and generated Secret |
| `SopsSecrets.<name>.targetName` | string | Map key | Name of the generated Secret |
| `SopsSecrets.<name>.type` | string | `Opaque` | Kubernetes Secret type |

## Simple Secrets

To create a simple secret referencing an external secret, use the following example and place it in your values file. You can optionally set `type` (for example, `kubernetes.io/dockerconfigjson` for image pull secrets):

```yaml
SimpleSecrets:
  - name: test-secret
    dataSecretKey: mySecret
    remoteRefKey: /my-path/test-secret
  - name: ghcr-pull-secret
    dataSecretKey: .dockerconfigjson
    remoteRefKey: /k8s-prod/pull-secrets/ghcr
    type: kubernetes.io/dockerconfigjson
```

## JSON Secrets

`JsonSecrets` expects the upstream value to be a JSON object (string) where each entry maps directly to the resulting Kubernetes `Secret` data. This follows the [External Secrets Operator "all keys" guide](https://external-secrets.io/latest/guides/all-keys-one-secret/).

Store the SSM parameter value similar to:

```json
{"MONGO_INITDB_ROOT_USERNAME":"root","MONGO_INITDB_ROOT_PASSWORD":"example"}
```

and reference it in the chart:

```yaml
JsonSecrets:
  - name: app-env
    remoteRefKey: /env/app
```

Every JSON key is copied verbatim into the generated `Secret` and values remain as plain strings.

## SOPS Secrets

`SopsSecrets` requires the [SOPS Secrets Operator](https://github.com/isindir/sops-secrets-operator) and a decryption identity available to the operator. When the parent chart aliases this dependency as `esm`, set values like these:

```yaml
esm:
  SopsSecrets:
    app-env:
      stringData:
        DATABASE_URL: ENC[...]
        REDIS_URL: ENC[...]
      sops: {} # Replace with the complete sops block from the encrypted manifest.
```

For a direct installation of this chart, put `SopsSecrets` at the top level.

Start with one `SopsSecret` manifest per entry. Set `apiVersion: isindir.github.com/v1alpha3`, `kind: SopsSecret`, and `metadata.name` to the map key, then put the target Secret name and its string values in `spec.secretTemplates[0].name` and `spec.secretTemplates[0].stringData`. Encrypt that manifest using your operator's SOPS recipient:

```sh
sops --mac-only-encrypted encrypt --age "$SOPS_AGE_RECIPIENT" \
  --encrypted-regex '^stringData$' app-env.yaml > app-env.enc.yaml
```

Copy the encrypted `spec.secretTemplates[0].stringData` and the entire top-level `sops` block into the same values entry. Encrypt the manifest before copying these blocks because SOPS binds each encrypted value to its field path. Use `namespace`, `targetName`, and `type` if the source manifest specifies overrides.

For the same per-key result as `JsonSecrets`, put each JSON object property under `stringData` before encryption. The generated Secret has one data entry per key. To keep an entire JSON document in one Secret key, put the JSON string under that key before encrypting. This also works for `.dockerconfigjson` with `type: kubernetes.io/dockerconfigjson`.
