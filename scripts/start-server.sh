#!/bin/bash
# start-server.sh - Запуск llama-server

MODEL_PATH=${1:-"/home/ase/Qwen3-14B-GGUF/Qwen3-14B-Q4_K_M.gguf"}

if [ ! -f "$MODEL_PATH" ]; then
    echo "❌ Модель не найдена: $MODEL_PATH"
    echo "Использование: ./start-server.sh /путь/к/модели.gguf"
    exit 1
fi

echo "🚀 Запуск llama-server с моделью: $MODEL_PATH"

cd ~/llama.cpp/build
./bin/llama-server \
  -m "$MODEL_PATH" \
  --host 0.0.0.0 \
  --port 8080 \
  -ngl 99 \
  -c 32768 \
  -b 4096 \
  -ctk q8_0 \
  -ctv q8_0
