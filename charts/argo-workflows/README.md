# Argo Workflows

This chart wraps upstream chart `2.0.20` (Argo Workflows `v4.1.7`). It deploys the workflow controller and Argo Server with upstream defaults.

## Install from this repository

```sh
helm dependency update charts/argo-workflows
helm upgrade --install argo-workflows charts/argo-workflows \
  --namespace argo --create-namespace
```

The upstream install and upgrade hook applies the full Workflow CRDs by default. If you manage the CRDs separately, set `argo-workflows.crds.install=false`.

## Values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `argo-workflows.enabled` | bool | `true` | Include the Argo Workflows subchart. |
| `esm.enabled` | bool | `true` | Include the external-secrets-manager subchart. |
| `esm.JsonSecrets` | list | unset | Create Kubernetes Secrets from remote JSON objects. |
| `sealed-secrets-manager` | map | `{}` | Secret names mapped to keys and their [`kubeseal` ciphertext](https://github.com/komailo/helm-charts/tree/main/charts/sealed-secrets-manager). |
| `argo-workflows.crds.install` | bool | `true` | Install and upgrade the Workflow CRDs. |
| `argo-workflows.crds.full` | bool | `true` | Install full CRDs with OpenAPI schemas. |
| `argo-workflows.server.enabled` | bool | `true` | Deploy Argo Server for the UI and API. |
| `argo-workflows.workflow.serviceAccount.create` | bool | `false` | Create the ServiceAccount used to run workflows. |

Put upstream values under `argo-workflows`. To use the chart-created workflow ServiceAccount, set `argo-workflows.workflow.serviceAccount.create=true` and set `spec.serviceAccountName: argo-workflow` in your Workflow. See the [upstream chart documentation](https://github.com/argoproj/argo-helm/tree/argo-workflows-2.0.20/charts/argo-workflows) for the full values reference.

Set `esm.JsonSecrets` to read JSON parameters through External Secrets Operator. The default store is the `aws-ssm-parameter-store-default` ClusterSecretStore. Each JSON key becomes a key in the Kubernetes Secret.
