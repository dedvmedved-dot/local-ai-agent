# Ошибки и решения

| Ошибка | Решение |
|:---|:---|
| CUDA out of memory | Уменьшите контекст |
| address already in use | kill -9 PID |
| Connection refused | Запустите сервер |
# Типичные ошибки и их решение

## Сервер не запускается

| Ошибка | Решение |
|:---|:---|
| `No such file or directory` | Проверьте путь к модели: `ls -la /путь/к/файлу` |
| `CUDA out of memory` | Уменьшите контекст: `-c 16384` или batch size: `-b 2048` |
| `address already in use` | Убейте процесс на порту: `sudo lsof -i :8080` → `kill -9 PID` |

## Агент не подключается

| Ошибка | Решение |
|:---|:---|
| `Connection refused` | Запущен ли сервер? `curl http://localhost:8080/v1/models` |
| `Failed to initialize agent` | Проверьте конфиг: `hermes config show` |
| `Model not found` | Проверьте `model.default` в config.yaml |

## Медленная работа

| Симптом | Решение |
|:---|:---|
| GPU Util <50% | Увеличьте batch size: `-b 4096` |
| VRAM >15.5 GB | Уменьшите контекст или выберите модель меньшего размера |
| TTFT >1 секунда | Включите prompt caching в конфиге Hermes |

## WSL2 сеть

| Симптом | Решение |
|:---|:---|
| Windows не видит WSL2 | Настройте bridged-режим (см. docs/NETWORK.md) |
| WSL2 не видит Windows | Используйте IP-адрес Windows (не localhost) |