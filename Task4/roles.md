| Роль  | Права роли | Группы пользователей |
| --- | --- | --- |
| reader | `apiGroups: [""] resources: ["pods"] verbs: ["get", "list", "watch"] `  | владелец продукта, бизнес-аналитик, разработчик |
| devops | reader + `apiGroups: [""] resources: ["pods"] verbs: ["create", "delete", "list"]` | DevOps |
| admin | `- apiGroups: ["", "apps", "batch"] resources: ["pods", "services", "configmaps", "secrets", "deployments", "jobs"] verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]` | инженер по эксплуатации |
| security-engineer  | `apiGroups: ["rbac.authorization.k8s.io"] resources: ["roles", "rolebindings"] verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]`, `apiGroups: ["", "apps", "batch"] resources: ["secrets"] verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]`  | Специалист службы безопасности (в настоящий момент отсутствующая роль)  |
