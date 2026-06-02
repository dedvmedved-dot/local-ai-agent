#!/bin/bash
# check-gpu.sh - Проверка GPU и CUDA

echo "=== Проверка GPU ==="
nvidia-smi --query-gpu=name,memory.total,memory.used --format=csv

echo ""
echo "=== Проверка CUDA ==="
nvcc --version | grep "release"

echo ""
echo "=== Загрузка GPU ==="
nvidia-smi --query-gpu=utilization.gpu --format=csv
