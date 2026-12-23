# ARC runner scale set

This chart wraps an upstream GitHub Actions Runner Controller (ARC) runner scale set.
Install the [ARC controller](../arc-controller/) and Sealed Secrets first.

| Value | Default | Description |
| --- | --- | --- |
| `gha-runner-scale-set.enabled` | `false` | Enable the upstream runner scale set after you configure its GitHub scope and credentials. |
| `gha-runner-scale-set` | Upstream defaults | Runner name, scope, limits, controller service account, and pod template. |
| `networkPolicy.enabled` | `false` | Restrict runner pods with the `ci-runner: github-actions` label to DNS and public HTTP or HTTPS. |
| `sealed-secrets-manager.secrets` | `[]` | Encrypted credentials for the runner scale set. |

The network policy permits DNS to CoreDNS in `kube-system` and blocks private IPv4 address ranges. It uses the Kubernetes network policy implementation on the target cluster.
Privileged runner containers can bypass node security controls. The policy does not provide a security boundary against malicious privileged containers.

See the [upstream scale-set configuration](https://docs.github.com/en/actions/how-tos/manage-runners/use-actions-runner-controller/deploy-runner-scale-sets) and [Sealed Secrets Manager](../sealed-secrets-manager/).
