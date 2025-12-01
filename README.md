# ClickHouse Single-node Helm Chart (Example)

Это простая Helm Chart конфигурация для автоматического развертывания single-инсталляции ClickHouse в Kubernetes.

## Технические требования
1. Single-инсталляция ClickHouse реализована через StatefulSet с `replicaCount: 1`.
2. Возможность указать желаемую версию ClickHouse через `values.yaml` (`image.tag`) или `--set image.tag=<version>`.
3. Возможность указать список пользователей с паролями в `values.yaml` (секция `users:`). При установке создаётся Kubernetes Secret содержащий `users.xml`.

## Состав решения (файлы)
- `Chart.yaml` — метаданные чарта.
- `values.yaml` — параметры по-умолчанию (версия образа, пользователи, ресурсы и т.д.).
- `templates/` — Kubernetes-манифесты:
  - `statefulset.yaml` — StatefulSet для ClickHouse.
  - `service.yaml` — Service для HTTP и TCP портов.
  - `configmap.yaml` — небольшой конфиг ClickHouse.
  - `secret-users.yaml` — Secret, содержащий `users.xml` (см. ниже).
  - `_helpers.tpl` — вспомогательные шаблоны Helm.
  - `_notes.txt` — краткие подсказки после установки.

## Пошаговый план и пояснения

### 1) Выбор подхода: Helm chart
**Почему Helm?** Helm — стандартный инструмент для package-стиля управления Kubernetes-манифестами. Он позволяет:
- параметризовать конфигурации (в values.yaml),
- переиспользовать шаблоны,
- версионировать и откатывать релизы (`helm rollback`).

Для этой задачи Helm отлично подходит, потому что требуется параметризация версии ClickHouse и списка пользователей.

### 2) Контейнерный образ и версия ClickHouse
В `values.yaml` указаны:
```yaml
image:
  repository: clickhouse/clickhouse-server
  tag: "23.8.1"
```
— это позволяет при установке `helm install` или `helm upgrade` поменять версию: `--set image.tag=23.9.2`.

### 3) Single-инсталляция — StatefulSet
ClickHouse — stateful приложение. StatefulSet даёт:
- стабильные имена подов,
- корректную работу с персистентными томами (если включены).
Replica count установлен в `1` по умолчанию.

### 4) Конфигурация ClickHouse
Конфигурация складывается из ConfigMap (короткий фрагмент `custom.xml`) и Secret с `users.xml`.
В production-конфигурации обычно монтируют полный набор файлов конфигурации в `/etc/clickhouse-server`.

### 5) Пользователи и секреты
Список пользователей задаётся в `values.yaml` в разделе `users:`. Helm-шаблон генерирует XML и сохраняет его в Kubernetes Secret.
**Примечание по безопасности:** Kubernetes Secret хранит данные в base64; это не шифрование. Для production использовать SealedSecrets, HashiCorp Vault, KMS, или другой менеджер секретов.

### 6) Порты и доступ
Service экспонирует порты:
- HTTP: 8123 (REST/HTTP интерфейс)
- TCP: 9000 (нативный протокол ClickHouse)

Для локальной проверки удобно использовать `kubectl port-forward`.

### 7) Персистентность
В values есть секция `persistence` (по-умолчанию выключена). При желании включите `persistence.enabled: true` и задайте `storageClass` и `size`.

### 8) Как установить (пример)
```bash
helm install my-clickhouse /path/to/clickhouse-helm-chart --set image.tag=23.8.1 --set users.default=mysecret
```
Или изменить несколько пользователей:
```bash
helm install my-clickhouse /path/to/clickhouse-helm-chart --set users.default=pass1 --set users.reader=pass2
```

### 9) Как подключиться
Получите имя Pod:
```
kubectl get pods -l app=clickhouse-single
```
Порт-форвардинг:
```
kubectl port-forward svc/clickhouse-single-<release> 8123:8123
```
Подключение через clickhouse-client (если установлен локально):
```
clickhouse-client --host 127.0.0.1 --port 9000 --user default --password default_password
```

