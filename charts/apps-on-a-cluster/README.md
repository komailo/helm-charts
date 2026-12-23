# Apps on a cluster

This chart renders Argo CD Applications for one destination cluster. Install or render it in the Argo CD namespace.

| Value | Purpose |
| --- | --- |
| `clusterApps` | Application definitions. The default empty list renders no Applications. |
| `clusterName` | Name of the registered Argo CD destination cluster. Set it when you supply Applications. |
| `appChartRepoUrl` | OCI URL that selects the naming and values layout for app-chart Applications. |
| `helmValuesRepoUrl` | Git repository with cluster overrides. For AVP applications, use an HTTPS GitHub repository URL. |
| `helmValuesPath` | Directory for cluster overrides relative to the root of the values repository. Leave it empty to use the repository root. |
| `clusterApps[].applicationName` | Optional Application base name. The cluster name is appended. |
| `clusterApps[].valuesPath` | Optional override for the chart values directory relative to `helmValuesPath`. |
| `argocdManifestRepoUrl` | Git source for charts under `charts/` when an application entry omits `chartRepoUrl`. |

Pass the cluster registry values and set the destination name when you render the chart.

```sh
helm template cluster-charts-example ./charts/apps-on-a-cluster \
  --namespace argocd --set-string clusterName=example \
  --values /path/to/cluster-example.yaml
```
