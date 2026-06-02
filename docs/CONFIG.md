# Конфигурация

## Параметры llama-server

| Параметр | Значение |
|:---|:---|
| -m | путь к модели |
| --host 0.0.0.0 | все интерфейсы |
| --port 8080 | порт |
| -ngl 99 | все слои на GPU |
| -c 32768 | контекст |
| -b 4096 | размер пакета (batch size) |

# Конфигурация компонентов

## Параметры llama-server

| Параметр | Значение | Назначение |
|:---|:---|:---|
| `-m` | путь к .gguf | Файл модели |
| `--host 0.0.0.0` | все интерфейсы | Доступ из сети |
| `--port 8080` | порт | API endpoint |
| `-ngl 99` | 99 слоёв | Всё на GPU |
| `-c 32768` | контекст | 32K токенов |
| `-b 4096` | batch size | Токенов за проход |
| `-ctk q8_0` | KV кэш | 8-битные ключи |
| `-ctv q8_0` | KV кэш | 8-битные значения |

## Конфигурация Hermes Agent (~/.hermes/config.yaml)

```yaml
model:
  default: Qwen3-14B-Q4_K_M.gguf
  provider: custom
  base_url: http://localhost:8080/v1
  context_length: 32768

toolsets:
  - hermes-cli
  - hermes-terminal
  - hermes-filesystem

display:
  streaming: true
  personality: devops_guru
