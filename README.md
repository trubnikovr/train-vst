# Установка и запуск DDSP (Windows, Python 3.10)
# 🐍 Создание и использование виртуального окружения (Windows, Python 3.10+)

Этот документ содержит минимальные шаги для настройки изолированного окружения проекта на операционной системе Windows с использованием PowerShell.

## 1. Проверка установки Python

Прежде чем начать, убедитесь, что Python версии 3.10 или выше установлен и доступен в системе.

* Откройте **PowerShell**.
* Выполните команду для проверки версии:

    ```powershell
    python --version
    ```

    > ✅ **Ожидаемый результат:** Должна отобразиться версия **Python 3.10.x** или новее.

## 2. Разрешение скриптов PowerShell (При необходимости)

В Windows по умолчанию может быть запрещено выполнение скриптов `.ps1`. Чтобы активировать виртуальное окружение, временно разрешите выполнение скриптов **только для текущей сессии** (самый безопасный вариант):

```powershell
Set-ExecutionPolicy -Scope Process Bypass





# MacOS
pip install -U pip setuptools wheel
brew install libsndfile portaudio ffmpeg
pip install --no-binary=:all: "protobuf==3.20.3"
pip install "tensorflow-macos==2.12.0"
pip install -r requirements.txt
pip install --no-deps "ddsp[data_preparation]==3.6.0"
pip install gin-config
pip install --no-deps "crepe==0.0.10"
pip install gin-config "note-seq<0.0.4" cloudml-hypertune dill google-cloud-storage
pip install "tensorflow-probability==0.20.0"
pip install tensorflow-datasets
pip install mir-eval
pip install future
pip install "dill==0.3.4"
pip install "tflite-support"
pip install "tensorflowjs<3.19"