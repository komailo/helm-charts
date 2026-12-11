# Sealed Secrets Manager

This chart renders Bitnami `SealedSecret` resources. Install the [Sealed Secrets controller and CRD](../sealed-secrets/README.md) in the target cluster first. The controller creates a Kubernetes Secret with the same name and namespace. The default Secret type is `Opaque`.

## Values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `secrets` | list | Empty | Sealed Secrets to create when installing this chart directly. |
| `sealed-secrets-manager.secrets` | list | Empty | The same list under the dependency name in a parent chart. Standalone installs also accept this path. |
| `secrets[].name` | string | Required | Name of the SealedSecret and generated Secret. |
| `secrets[].namespace` | string | Release namespace | Namespace of both resources. Create it before deploying if it differs from the release namespace. |
| `secrets[].encryptedData` | map | Required | Nonempty map of Secret data keys to nonempty `kubeseal` ciphertext strings. |
| `secrets[].labels` | map | Empty | Labels on the SealedSecret. |
| `secrets[].annotations` | map | Empty | Annotations on the SealedSecret, including sealing scope annotations when needed. |
| `secrets[].template` | map | Empty | Native `spec.template` for the generated Secret. Supports fields such as `type`, `immutable`, `metadata`, and `data`. The controller evaluates expressions in `template.data`. |
| `sealed-secrets-manager.<name>` | map | Empty | Existing flat form. Maps data keys to ciphertext and uses the release namespace. |

This values file works for a parent chart or a direct install. It creates a registry Secret and an existing flat-form Secret.

```yaml
sealed-secrets-manager:
  secrets:
    - name: ghcr-pull-secret
      namespace: gather-hub
      encryptedData:
        .dockerconfigjson: "Ag..."
      template:
        type: kubernetes.io/dockerconfigjson
  app-credentials:
    api-token: "Ag..."
```

The list can contain the same name in different namespaces. Each namespace and name pair must be unique across the list and flat form. A flat-form Secret named `secrets` still works when its value is a map. Helm reserves `global` in dependency values.

Use the target cluster's public sealing certificate. By default, `kubeseal` uses [strict scope](https://github.com/bitnami/sealed-secrets#scopes), which binds each ciphertext value to the rendered name and namespace. Reseal the values if you change either. For a different scope, seal using that scope and set the corresponding annotation on the list entry.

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

Copy the output into the entry’s `encryptedData.api-token` in `values.yaml`. For the flat form, use `sealed-secrets-manager.app-credentials.api-token`. To rotate the token, replace that value and keep the other ciphertext entries. You need only the public certificate and the new value.

## Seal several keys together

Generate a Secret locally and pipe it to `kubeseal`, then copy the entries from `spec.encryptedData` in the output into the list entry’s `encryptedData` or into `sealed-secrets-manager.app-credentials` for the flat form.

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

## Regression check

Run `ruby .scripts/test-sealed-secrets-manager.rb` from the repository root. The check renders standalone and dependency charts with Helm and asserts the registry Secret and legacy output.
