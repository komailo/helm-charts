# Sealed Secrets Manager

This chart renders one Bitnami `SealedSecret` per entry in `values.yaml`. Install the [Sealed Secrets controller and CRD](../sealed-secrets/README.md) in the target cluster first. The controller creates an `Opaque` Kubernetes Secret with the same name and namespace.

## Values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `sealed-secrets-manager` | map | `{}` | Secret names mapped to Secret data keys and their `kubeseal` ciphertext strings. |

```yaml
sealed-secrets-manager:
  app-credentials:
    api-token: "Ag..."
    client-secret: "Ag..."
  backup-credentials:
    password: "Ag..."
```

The same values layout works when `sealed-secrets-manager` is listed as a dependency of a parent chart. Helm reserves the `global` key in dependency values, so use a different Secret name when installing this chart as a dependency.

Use the target cluster's public sealing certificate and [strict scope](https://github.com/bitnami/sealed-secrets#scopes), the default in `kubeseal`. Strict scope binds ciphertext to the Secret name in the map and the Helm release namespace. Reseal the values if you change either.

## Add or rotate one key

Fetch the public sealing certificate while connected to the target cluster. Use the controller's Service name and namespace. The example matches the install command in the controller chart's README.

```sh
kubeseal --fetch-cert --controller-name sealed-secrets \
  --controller-namespace sealed-secrets > sealed-secrets.pem
```

Pipe the new value from your secret store or a local file into `kubeseal`. It encrypts the exact bytes from stdin, including a trailing newline if present.

```sh
kubeseal --raw --scope strict --cert sealed-secrets.pem \
  --namespace apps --name app-credentials < /path/to/api-token
```

Copy the output into `sealed-secrets-manager.app-credentials.api-token` in `values.yaml`. To rotate the token, replace that entry and keep the other ciphertext entries. You need only the public certificate and the new value.

## Seal several keys together

Generate a Secret locally and pipe it to `kubeseal`, then copy the entries from `spec.encryptedData` in the output into `sealed-secrets-manager.app-credentials`.

```sh
kubectl create secret generic app-credentials --namespace apps --dry-run=client \
  --from-file=api-token=/path/to/api-token \
  --from-file=client-secret=/path/to/client-secret -o yaml |
  kubeseal --scope strict --cert sealed-secrets.pem --format yaml
```

## Render and deploy

Inspect the rendered names, namespace, and encrypted keys before syncing in GitOps or applying the chart with Helm. Keep only ciphertext in `values.yaml`.

```sh
helm template app-secrets charts/sealed-secrets-manager --namespace apps --values values.yaml
helm upgrade --install app-secrets charts/sealed-secrets-manager \
  --namespace apps --create-namespace --values values.yaml
kubectl --namespace apps wait --for=condition=Synced sealedsecret/app-credentials --timeout=60s
```
