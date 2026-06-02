# Установка

## 1. WSL2
```powershell
wsl --install
```

## 2. CUDA
```bash
wget https://developer.download.nvidia.com/compute/cuda/repos/wsl-ubuntu/x86_64/cuda-keyring_1.1-1_all.deb
sudo dpkg -i cuda-keyring_1.1-1_all.deb
sudo apt update
sudo apt install -y cuda-toolkit-12-6
```

## 3. Hermes Agent
```bash
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
source ~/.bashrc
```



# Подробная инструкция по установке

## Предварительные требования

1. **Windows 10/11** с активированным WSL2
2. **Видеокарта NVIDIA** с драйвером 535.88+
3. **Git** и **терминал** (PowerShell, Windows Terminal)

## Пошаговая установка

### Шаг 1. Установка WSL2

```powershell
# PowerShell (администратор)
wsl --install
# Перезагрузитесь

#Шаг 2. Установка CUDA в WSL2
# В Ubuntu WSL2
wget https://developer.download.nvidia.com/compute/cuda/repos/wsl-ubuntu/x86_64/cuda-keyring_1.1-1_all.deb
sudo dpkg -i cuda-keyring_1.1-1_all.deb
sudo apt update
sudo apt install -y cuda-toolkit-12-6

#Шаг 3. Сборка llama.cpp
git clone https://github.com/ggerganov/llama.cpp
cd llama.cpp
mkdir build && cd build
cmake .. -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES="89"
cmake --build . --config Release -j $(nproc)

#Шаг 4. Скачивание модели
#Рекомендуемые модели:

#Модель	Размер	Ссылка
#Qwen3-14B-Q4_K_M	8.38 GB	Hugging Face
#Qwen3-7B-Q4_K_M	4.5 GB	Hugging Face

#Шаг 5. Установка Hermes Agent
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
source ~/.bashrc

#Шаг 6. Запуск
# Терминал 1: сервер
cd ~/llama.cpp/build
./bin/llama-server -m /путь/к/модели.gguf --host 0.0.0.0 --port 8080 -ngl 99 -c 32768 -b 4096

# Терминал 2: агент
hermes

