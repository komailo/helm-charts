## Bootstrap

```sh
CLUSTER_NAME=
ACCESS_KEY=
ACCESS_KEY_SECRET=
echo -n "$ACCESS_KEY" > ./access-key
echo -n "$ACCESS_KEY_SECRET" > ./secret-access-key
kubectl create secret generic aws-iam-user-k8s-$CLUSTER_NAME --from-file=./access-key --from-file=./secret-access-key -n external-secrets
```

## Sealed Secrets values

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `sealed-secrets-manager` | map | `{}` | Secret names mapped to keys and their [`kubeseal` ciphertext](https://github.com/komailo/helm-charts/tree/main/charts/sealed-secrets-manager). |
