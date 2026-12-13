# Cloudflare Tunnel Remote

Deploys a connector for a tunnel already configured in Cloudflare.

## Existing Secret

Set `cloudflare-tunnel-remote.cloudflare.existingSecret` to a Kubernetes Secret in the release namespace. The Secret must contain a `tunnelToken` key. The chart reads the token from that Secret and skips creating its own Secret.

Use the bundled External Secrets Manager chart to sync the token from your secret store. This example assumes External Secrets Operator and the `aws-ssm-parameter-store-default` ClusterSecretStore are already configured.

```yaml
cloudflare-tunnel-remote:
  cloudflare:
    existingSecret: cloudflare-tunnel-token

esm:
  SimpleSecrets:
    - name: cloudflare-tunnel-token
      dataSecretKey: tunnelToken
      remoteRefKey: /example/cloudflare-tunnel/token
```

If you are migrating from `tunnel_token`, use a new Secret name and wait for the ExternalSecret to be ready before switching the tunnel. This lets Helm or Argo CD prune its previous Secret independently. Restart the Deployment after token rotation so cloudflared reads the updated environment variable.

## Values

| Parameter | Default | Description |
| --- | --- | --- |
| `cloudflare-tunnel-remote.enabled` | `true` | Render the tunnel Deployment, ServiceAccount, and inline Secret when applicable. |
| `cloudflare-tunnel-remote.cloudflare.existingSecret` | `""` | Name of the existing token Secret. Takes precedence over `tunnel_token`. |
| `cloudflare-tunnel-remote.cloudflare.tunnel_token` | `""` | Token used to create a Secret when `existingSecret` is unset. |
| `cloudflare-tunnel-remote.image.repository` | `docker.io/cloudflare/cloudflared` | Connector image repository. |
| `cloudflare-tunnel-remote.image.tag` | See `values.yaml` | Connector image tag and digest. |
| `cloudflare-tunnel-remote.image.pullPolicy` | `IfNotPresent` | Connector image pull policy. |
| `cloudflare-tunnel-remote.replicaCount` | `2` | Number of connector replicas. |
| `cloudflare-tunnel-remote.nameOverride` | `""` | Override the short name used in labels and generated names. |
| `cloudflare-tunnel-remote.fullnameOverride` | `""` | Override the generated resource names. |
| `cloudflare-tunnel-remote.serviceAccount.annotations` | `{}` | Annotations for the connector ServiceAccount. |
| `cloudflare-tunnel-remote.podAnnotations` | `{}` | Additional connector pod annotations. |
| `cloudflare-tunnel-remote.podLabels` | `{}` | Additional connector pod labels. |
| `esm.enabled` | `true` | Enable the External Secrets Manager dependency. |
| `esm.SimpleSecrets` | `[]` | ExternalSecret definitions for individual keys. |
| `sealed-secrets-manager` | `{}` | Secret names mapped to keys and their [`kubeseal` ciphertext](https://github.com/komailo/helm-charts/tree/main/charts/sealed-secrets-manager). |

See the [External Secrets Manager 2.0.0 documentation](https://github.com/komailo/helm-charts/tree/external-secrets-manager-2.0.0/charts/external-secrets-manager#configuration--feature-flags) for store and refresh settings.

The local templates are adapted from version 0.1.2 of the [Cloudflare Helm chart](https://github.com/cloudflare/helm-charts/tree/main/charts/cloudflare-tunnel-remote) under the [Apache License, Version 2.0](LICENSE).
