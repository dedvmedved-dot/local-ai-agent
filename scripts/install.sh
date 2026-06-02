#!/bin/bash
# install.sh - Установка зависимостей

set -e

echo "=== Установка локального AI-агента ==="

# Проверка WSL2
if ! grep -q Microsoft /proc/version; then
    echo "❌ Запустите в WSL2"
    exit 1
fi

# Обновление
sudo apt update && sudo apt upgrade -y

# Установка зависимостей
sudo apt install -y build-essential cmake git curl wget

# Установка Hermes Agent
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
source ~/.bashrc

echo "✅ Установка завершена"
