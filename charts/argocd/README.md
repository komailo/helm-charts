# Argo CD

This chart wraps upstream chart `argo-cd` version `10.1.3` (Argo CD `v3.4.5`).

## Install from this repository

```sh
helm dependency update charts/argocd
helm upgrade --install argocd charts/argocd --namespace argocd --create-namespace
```

The subchart installs and upgrades the Application, ApplicationSet, and AppProject CRDs by default. Set `argocd.crds.install=false` if you manage those CRDs separately.

## Values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `argocd.enabled` | bool | `true` | Include the Argo CD subchart. |
| `argocd.crds.install` | bool | `true` | Install and upgrade the Argo CD CRDs. |
| `argocd.crds.keep` | bool | `true` | Keep the Argo CD CRDs on uninstall. |
| `argocd.global.domain` | string | `argocd.example.com` | Set the default hostname for Argo CD. |
| `argocd.server.ingress.enabled` | bool | `false` | Create an Ingress for the Argo CD server. |
| `extraManifests` | list | `[]` | Kubernetes objects from deployment values. ApplicationSet expressions pass through to Argo CD. |

Put upstream values under the `argocd` dependency alias. See the [upstream chart documentation](https://github.com/argoproj/argo-helm/tree/argo-cd-10.1.3/charts/argo-cd) for the full values reference.

Register the Argo CD CRDs before installing with Applications, ApplicationSets, or AppProjects in `extraManifests`. Provision credentials for private repositories separately.
