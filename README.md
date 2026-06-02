# Локальный AI-агент
## Установка
См. docs/INSTALL.md

# Локальный AI-агент на базе Hermes Agent и llama.cpp

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub last commit](https://img.shields.io/github/last-commit/YOUR_USERNAME/local-ai-agent)](https://github.com/YOUR_USERNAME/local-ai-agent)

## 📖 О проекте

Этот проект содержит конфигурации, скрипты и документацию для развертывания полностью локального AI-агента на основе:
- **Hermes Agent** — AI-агент с памятью, инструментами и автообучением
- **llama.cpp** — быстрый бэкенд для инференса LLM
- **Qwen3-14B** — языковая модель 14B параметров (или аналогичная)

### ✨ Возможности

| Возможность | Статус |
|:---|:---|
| Локальный запуск LLM | ✅ |
| Интерфейс командной строки | ✅ |
| Долговременная память | ✅ |
| Инструменты (терминал, файлы) | ✅ |
| Автосоздание навыков | 🟡 |
| Web UI | 🔵 |
| Telegram шлюз | 🔵 |

### 📊 Производительность (на RTX 5080 16GB)

| Показатель | Значение |
|:---|:---|
| Скорость генерации | 70-80 токенов/сек |
| TTFT | 0.035-0.05 секунды |
| VRAM | 10-11 GB |
| Контекст | 32 768 токенов |

## 🚀 Быстрый старт

### Требования
- Windows 10/11 с поддержкой WSL2
- Видеокарта NVIDIA с 10+ GB VRAM
- 32+ GB RAM

### Установка за 5 минут

```bash
# 1. Клонировать репозиторий
git clone https://github.com/YOUR_USERNAME/local-ai-agent.git
cd local-ai-agent

# 2. Запустить скрипт установки
chmod +x scripts/install.sh
./scripts/install.sh

# 3. Скачать модель (ссылки в docs/MODELS.md)
# 4. Запустить сервер
./scripts/start-server.sh /путь/к/модели.gguf

# 5. Запустить агента
hermes
