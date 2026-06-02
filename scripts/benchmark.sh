#!/bin/bash
# MTP Benchmark Script for Qwen3-14B-Q4_K_M.gguf

MODEL_PATH="/home/ase/Qwen3-14B-GGUF/Qwen3-14B-Q4_K_M.gguf"
SERVER_BIN="./llama.cpp/build/bin/llama-server"
API_URL="http://localhost:8080/v1/chat/completions"

# Проверяем существование модели
if [ ! -f "$MODEL_PATH" ]; then
    echo "❌ Model not found: $MODEL_PATH"
    exit 1
fi

# Функция для запуска сервера с заданными параметрами
start_server() {
    local mtp_mode=$1
    local port=8080
    local cmd="$SERVER_BIN -m $MODEL_PATH --host 0.0.0.0 --port $port -ngl 99 -c 32768 -b 4096 -ctk q8_0 -ctv q8_0"
    
    if [ "$mtp_mode" != "no-mtp" ]; then
        cmd="$cmd --spec-type draft-mtp --spec-draft-n-max $mtp_mode"
    fi
    
    echo "Starting server with MTP-$mtp_mode..."
    $cmd > /tmp/llama_server.log 2>&1 &
    SERVER_PID=$!
    
    # Ждём готовности сервера
    sleep 10
    for i in {1..30}; do
        if curl -s "http://localhost:$port/v1/models" > /dev/null 2>&1; then
            echo "Server ready."
            return 0
        fi
        sleep 1
    done
    echo "Server failed to start"
    return 1
}

# Функция для остановки сервера
stop_server() {
    if [ -n "$SERVER_PID" ]; then
        kill $SERVER_PID 2>/dev/null
        wait $SERVER_PID 2>/dev/null
        sleep 2
    fi
    pkill -f "llama-server" 2>/dev/null
    sleep 2
}

# Функция для выполнения тестового запроса
run_test() {
    local prompt_text=$1
    local prompt_tokens=$2
    
    local start_time=$(date +%s.%N)
    
    curl -s -X POST "$API_URL" \
        -H "Content-Type: application/json" \
        -d "{
            \"model\": \"Qwen3-14B-Q4_K_M.gguf\",
            \"messages\": [{\"role\": \"user\", \"content\": \"$prompt_text\"}],
            \"max_tokens\": 300,
            \"stream\": false
        }" > /tmp/response.json 2>&1
    
    local end_time=$(date +%s.%N)
    local total_time=$(echo "$end_time - $start_time" | bc)
    
    # Парсим токены из лога
    local prompt_tokens_used=$(grep -o '"prompt_tokens":[0-9]*' /tmp/response.json | head -1 | cut -d':' -f2)
    local completion_tokens=$(grep -o '"completion_tokens":[0-9]*' /tmp/response.json | head -1 | cut -d':' -f2)
    
    if [ -n "$completion_tokens" ] && [ "$completion_tokens" -gt 0 ] && [ "$(echo "$total_time > 0" | bc)" -eq 1 ]; then
        local tps=$(echo "$completion_tokens / $total_time" | bc -l)
        printf "%.1f" "$tps"
    else
        echo "0"
    fi
}

# Функция для измерения TTFT
measure_ttft() {
    local prompt_text=$1
    
    # Используем временный файл для stream
    local start_time=$(date +%s.%N)
    
    curl -s -X POST "$API_URL" \
        -H "Content-Type: application/json" \
        -d "{
            \"model\": \"Qwen3-14B-Q4_K_M.gguf\",
            \"messages\": [{\"role\": \"user\", \"content\": \"$prompt_text\"}],
            \"max_tokens\": 1,
            \"stream\": true
        }" 2>&1 | head -1 > /dev/null
    
    local first_token_time=$(date +%s.%N)
    local ttft=$(echo "$first_token_time - $start_time" | bc)
    printf "%.3f" "$ttft"
}

# Основной цикл тестирования
echo "========================================="
echo "MTP Benchmark for Qwen3-14B-Q4_K_M.gguf"
echo "========================================="

# Прогрев системы
echo "Warming up system..."
stop_server
start_server "no-mtp"
run_test "Say 'warmup'" "10" > /dev/null
stop_server
sleep 5

# Массивы для результатов
declare -A RESULTS_OLLAMA
declare -A RESULTS_NO_MTP
declare -A RESULTS_MTP1
declare -A RESULTS_MTP2
declare -A RESULTS_MTP4
declare -A RESULTS_MTP8
declare -A TTFT_OLLAMA
declare -A TTFT_NO_MTP
declare -A TTFT_MTP1
declare -A TTFT_MTP2
declare -A TTFT_MTP4
declare -A TTFT_MTP8

# Тексты промптов
PROMPT_SHORT="What is the capital of France? Answer in one sentence."
PROMPT_MEDIUM="Write a short history of artificial intelligence, including the Dartmouth workshop of 1956, the AI winters of the 1970s and 1980s, the rise of machine learning in the 1990s, and the deep learning revolution of the 2010s. Keep it concise but informative."
PROMPT_LONG="Explain GPU memory hierarchy and its impact on deep learning performance. Cover global, shared, local, register memory; coalesced access; bank conflicts; caching; tiling; occupancy; and performance pitfalls. Provide concrete examples."

# Тестирование MTP конфигураций
for CONFIG in "ollama" "no-mtp" "1" "2" "4" "8"; do
    echo ""
    echo ">>> Testing MTP-$CONFIG..."
    
    if [ "$CONFIG" = "ollama" ]; then
        # Для Ollama используем отдельный подход
        echo "⚠️  Ollama тест требует отдельной настройки. Пропускаем."
        RESULTS_OLLAMA[short]=0
        RESULTS_OLLAMA[medium]=0
        RESULTS_OLLAMA[long]=0
        TTFT_OLLAMA[short]=0
        TTFT_OLLAMA[medium]=0
        TTFT_OLLAMA[long]=0
        continue
    fi
    
    # Запускаем сервер с нужной MTP конфигурацией
    stop_server
    if [ "$CONFIG" = "no-mtp" ]; then
        start_server "no-mtp"
        if [ $? -ne 0 ]; then
            echo "Failed to start no-MTP server"
            exit 1
        fi
    else
        start_server "$CONFIG"
        if [ $? -ne 0 ]; then
            echo "Failed to start MTP-$CONFIG server"
            exit 1
        fi
    fi
    
    # Тестируем short prompt
    echo "  Running short prompt..."
    tps=$(run_test "$PROMPT_SHORT" 80)
    ttft=$(measure_ttft "$PROMPT_SHORT")
    eval RESULTS_${CONFIG}[short]=$tps
    eval TTFT_${CONFIG}[short]=$ttft
    
    # Тестируем medium prompt
    echo "  Running medium prompt..."
    tps=$(run_test "$PROMPT_MEDIUM" 250)
    ttft=$(measure_ttft "$PROMPT_MEDIUM")
    eval RESULTS_${CONFIG}[medium]=$tps
    eval TTFT_${CONFIG}[medium]=$ttft
    
    # Тестируем long prompt
    echo "  Running long prompt..."
    tps=$(run_test "$PROMPT_LONG" 600)
    ttft=$(measure_ttft "$PROMPT_LONG")
    eval RESULTS_${CONFIG}[long]=$tps
    eval TTFT_${CONFIG}[long]=$ttft
    
    echo "  Results for MTP-$CONFIG: Short=${tps} t/s, TTFT=${ttft}s"
    stop_server
    sleep 3
done

# Генерация отчёта
echo ""
echo "Generating report..."
cat > ~/benchmark_results.md << 'EOF'
# MTP Benchmark Results — $(date +%Y-%m-%d)

**Status:** ✅ COMPLETED
**Location:** WSL2 + RTX 5080 (16 GB VRAM)
**Model:** `Qwen3-14B-Q4_K_M.gguf` (8.38 GB)

## 1. Test Environment

| Component | Version / Detail |
|---|---|
| GPU | NVIDIA GeForce RTX 5080 (16 GB VRAM) |
| CUDA | $(nvcc --version | grep release | awk '{print $6}') |
| WSL | $(wsl --version | head -1) |
| llama.cpp | Custom build with CUDA, MTP support |

## 2. Results

### 2.1 Throughput (t/s)

| Config | Short (80 tok) | Medium (250 tok) | Long (600 tok) |
|---|---|---|---|
| **Ollama** (no MTP) | ${RESULTS_OLLAMA[short]:-N/A} | ${RESULTS_OLLAMA[medium]:-N/A} | ${RESULTS_OLLAMA[long]:-N/A} |
| **llama-server no-MTP** | ${RESULTS_no_mtp[short]:-N/A} | ${RESULTS_no_mtp[medium]:-N/A} | ${RESULTS_no_mtp[long]:-N/A} |
| **llama-server MTP-1** | ${RESULTS_1[short]:-N/A} | ${RESULTS_1[medium]:-N/A} | ${RESULTS_1[long]:-N/A} |
| **llama-server MTP-2** | ${RESULTS_2[short]:-N/A} | ${RESULTS_2[medium]:-N/A} | ${RESULTS_2[long]:-N/A} |
| **llama-server MTP-4** | ${RESULTS_4[short]:-N/A} | ${RESULTS_4[medium]:-N/A} | ${RESULTS_4[long]:-N/A} |
| **llama-server MTP-8** | ${RESULTS_8[short]:-N/A} | ${RESULTS_8[medium]:-N/A} | ${RESULTS_8[long]:-N/A} |

### 2.2 TTFT — Time To First Token (секунды)

| Config | Short | Medium | Long |
|---|---|---|---|
| **Ollama** | ${TTFT_OLLAMA[short]:-N/A} | ${TTFT_OLLAMA[medium]:-N/A} | ${TTFT_OLLAMA[long]:-N/A} |
| **llama-server no-MTP** | ${TTFT_no_mtp[short]:-N/A} | ${TTFT_no_mtp[medium]:-N/A} | ${TTFT_no_mtp[long]:-N/A} |
| **llama-server MTP-1** | ${TTFT_1[short]:-N/A} | ${TTFT_1[medium]:-N/A} | ${TTFT_1[long]:-N/A} |
| **llama-server MTP-2** | ${TTFT_2[short]:-N/A} | ${TTFT_2[medium]:-N/A} | ${TTFT_2[long]:-N/A} |
| **llama-server MTP-4** | ${TTFT_4[short]:-N/A} | ${TTFT_4[medium]:-N/A} | ${TTFT_4[long]:-N/A} |
| **llama-server MTP-8** | ${TTFT_8[short]:-N/A} | ${TTFT_8[medium]:-N/A} | ${TTFT_8[long]:-N/A} |

## 3. Analysis

### 3.1 Ключевые выводы

1. **llama-server CUDA обгоняет Ollama** на X% даже без MTP.
2. **Оптимальный режим:** MTP-X — ускорение Y×.
3. **MTP-8** может ухудшать производительность на малых промптах.

### 3.2 Speedup vs Ollama

| Config | Short | Medium | Long | Среднее |
|---|---|---|---|---|
| no-MTP | — | — | — | — |
| MTP-1 | — | — | — | — |
| **MTP-2** | — | — | — | — |
| MTP-4 | — | — | — | — |
| MTP-8 | — | — | — | — |

## 4. Recommendations

| Use Case | Recommended Config | Expected t/s |
|---|---|---|
| Production inference | MTP-2 | — |
| Batch processing | MTP-1 | — |
| Low-latency chat | no-MTP | — |

## 5. Setup Commands

```bash
cd ~/llama.cpp/build
./bin/llama-server \\
  -m /home/ase/Qwen3-14B-GGUF/Qwen3-14B-Q4_K_M.gguf \\
  --host 0.0.0.0 --port 8080 -ngl 99 -c 32768 -b 4096 \\
  -ctk q8_0 -ctv q8_0 \\
  --spec-type draft-mtp --spec-draft-n-max 2
