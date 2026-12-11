# cert-manager

This chart wraps the upstream cert-manager Helm chart.

## Sealed Secrets values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `sealed-secrets-manager` | map | `{}` | Secret names mapped to keys and their [`kubeseal` ciphertext](https://github.com/komailo/helm-charts/tree/main/charts/sealed-secrets-manager). |
