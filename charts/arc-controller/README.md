# ARC controller

This chart wraps the GitHub Actions Runner Controller (ARC) scale-set controller and its custom resource definitions (CRDs).
Install the controller before the [runner scale-set chart](../arc-runner-scale-set/).

| Value | Default | Description |
| --- | --- | --- |
| `gha-runner-scale-set-controller.enabled` | `true` | Install the upstream controller chart. |
| `gha-runner-scale-set-controller` | Upstream defaults | Controller configuration. |

Use server-side apply when Argo CD installs the large CRDs. See the [ARC documentation](https://docs.github.com/en/actions/tutorials/use-actions-runner-controller/get-started).
