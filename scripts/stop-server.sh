#!/bin/bash
# stop-server.sh - Остановка llama-server

echo "🛑 Остановка llama-server..."
pkill -f "llama-server" && echo "✅ Сервер остановлен" || echo "⚠️ Сервер не найден"
