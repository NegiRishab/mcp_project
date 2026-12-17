# RDS CA bundle

Place the current AWS RDS CA bundle here on the deployment host as `global-bundle.pem`. The Compose migration and backend services mount it read-only. The certificate file is intentionally excluded from Git; obtain it from the official AWS RDS certificate documentation during deployment.