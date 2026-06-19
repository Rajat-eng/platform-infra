# Platform Runtime Ownership

This folder is split intentionally:

- `platform/k8s/base`: cluster primitives and integration manifests (StorageClass, SecretStore, ExternalSecret, namespace).
- `platform/helm/*`: shared runtime services (postgres, rabbitmq, redis) managed as Helm charts via Argo CD applications.

Why:

- primitives are easier to review as plain manifests;
- stateful/runtime dependencies benefit from chart versioning and environment values.
