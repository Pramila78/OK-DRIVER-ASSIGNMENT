@echo off
REM OKDriver CV Project - Quick Start Script for Windows
REM Usage: run.bat [command]

setlocal enabledelayedexpansion

set PROJECT_ROOT=%~dp0
cd /d "%PROJECT_ROOT%"

echo.
echo ====================================================
echo   OKDriver Computer Vision - Quick Start
echo ====================================================
echo.

REM Check if command provided
if "%1"=="" (
    echo Running setup...
    python setup.py
    goto end
)

if "%1"=="setup" (
    echo Running Project Setup...
    python setup.py
    goto end
)

if "%1"=="train" (
    echo Starting Model Training...
    python -c "from ultralytics import YOLO; model = YOLO('yolov8m.pt'); model.train(data='data/dataset.yaml', epochs=100)"
    goto end
)

if "%1"=="evaluate" (
    echo Running Comprehensive Evaluation...
    python src/evaluate.py
    goto end
)

if "%1"=="infer-image" (
    if "%2"=="" (
        echo Usage: run.bat infer-image ^<image_path^>
        goto end
    )
    echo Running Inference on Image: %2
    python src/inference.py --image %2 --model models/yolov8_traffic.pt
    goto end
)

if "%1"=="infer-video" (
    if "%2"=="" (
        echo Usage: run.bat infer-video ^<video_path^>
        goto end
    )
    echo Running Inference on Video: %2
    python src/inference.py --video %2 --model models/yolov8_traffic.pt
    goto end
)

if "%1"=="notebook" (
    echo Starting Jupyter Notebook...
    jupyter notebook notebooks/
    goto end
)

if "%1"=="help" (
    echo Available Commands:
    echo.
    echo   run.bat setup              - Setup environment (default)
    echo   run.bat train              - Train the model
    echo   run.bat evaluate           - Run evaluation
    echo   run.bat infer-image FILE   - Inference on single image
    echo   run.bat infer-video FILE   - Inference on video
    echo   run.bat notebook           - Start Jupyter notebook
    echo   run.bat help               - Show this help message
    echo.
    goto end
)

echo Unknown command: %1
echo Use 'run.bat help' for available commands
goto end

:end
echo.
echo Complete!
echo.
endlocal
