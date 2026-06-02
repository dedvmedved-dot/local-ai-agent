#!/bin/bash
# build-llamacpp.sh - Сборка llama.cpp с CUDA

set -e

echo "=== Сборка llama.cpp ==="

# Проверка CUDA
if ! command -v nvcc &> /dev/null; then
    echo "❌ CUDA не установлена"
    echo "Установите: https://developer.nvidia.com/cuda/wsl"
    exit 1
fi

# Клонирование
cd ~
if [ ! -d "llama.cpp" ]; then
    git clone https://github.com/ggerganov/llama.cpp
fi

cd llama.cpp
git pull

# Сборка
mkdir -p build && cd build
cmake .. -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES="89"
cmake --build . --config Release -j $(nproc)

echo "✅ Сборка завершена"
echo "📁 Бинарный файл: ~/llama.cpp/build/bin/llama-server"
