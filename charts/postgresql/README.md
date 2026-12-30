# PostgreSQL

This chart runs one instance per CloudNativePG cluster. The Barman Cloud plugin archives PostgreSQL write-ahead logs (WAL) and takes daily base backups. Barman sends both directly to the supplied resilient S3 bucket.

## Installation

Use Helm 4.3.1, Argo CD, Kubernetes with dynamic volume provisioning, Bitnami Sealed Secrets and a reachable HTTPS S3 endpoint. Install the [CNPG plugin for kubectl](https://cloudnative-pg.io/docs/1.31/kubectl-plugin/) for checks.

1. Publish the four charts. Sync the parent Application and check the destination of each child.
2. Check for an existing cert-manager installation. If present, use it and omit the certificates wrapper. Otherwise sync `cnpg-certificates` first.
3. Sync `cnpg-operator` and then `cnpg-barman` in `cnpg-system`. Wait for each controller and its CRDs before the next sync.
4. Apply the cluster values and sealed credentials. Sync `postgresql` in the database namespace. Verify the first backup and test recovery.

Use the [Barman installation guide](https://cloudnative-pg.io/plugin-barman-cloud/docs/installation/) for plugin prerequisites. Each entry selects a PostgreSQL major version. Record the deployed image and use the same major version for recovery.

## Values

| Key | Default | Use |
| --- | --- | --- |
| `clusterName` | empty | Kubernetes target supplied by Argo CD |
| `endpoint` | empty | Shared HTTPS S3 endpoint |
| `clusters` | [] | One entry for each PostgreSQL cluster |
| `clusters[].name` | required | Site name with a numbered suffix such as `oci-production-1-db1` |
| `clusters[].enabled` | false | Create this cluster and its backup schedule |
| `clusters[].postgresMajor` | required | 17 or 18, using the CNPG standard Trixie image |
| `clusters[].storageClass`, `clusters[].size` | required | Data volume |
| `clusters[].bootstrap.database` | bootstrap | Initial database with connections disabled |
| `clusters[].bootstrap.owner` | database name | Owner with no login or password |
| `clusters[].recovery` | unset | New cluster only. Set sourceName and optional targetTime |
| `sealed-secrets-manager.secrets` | [] | Per-cluster sealed credentials |

Each cluster uses `s3://postgres-backups-<name>/<name>/` and its own `<name>-backup-s3` Secret. Recovery also needs `<name>-source-s3` for read access to the source bucket. Keep names stable after creation.

CloudNativePG initializes one application database. The chart sets its owner to NOLOGIN with a null password. After initialization, a Database resource sets allowConnections to false. PostgreSQL rejects this change from a session connected to the target database. CloudNativePG can generate a bootstrap Secret internally. Apps use independent Database and DatabaseRole resources. For recovery, use the source bootstrap names. The Database resource also enforces the restriction after recovery.

## Backup limits

Barman retains a 14-day recovery window. It compresses WAL and base backups with gzip. The daily backup starts at 01:00 UTC and the first backup starts immediately.

PostgreSQL keeps unarchived WAL on its data volume. Monitor archive failures and free space. If S3 is unavailable, WAL can fill the volume. Check recovery through the last archived WAL before you rely on the backup.

Use the [plugin recovery guide](https://cloudnative-pg.io/plugin-barman-cloud/docs/usage/) for the external cluster configuration. The source ObjectStore has no retention policy. The new cluster archives to its own prefix.
