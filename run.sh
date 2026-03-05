#!/bin/bash
# OKDriver CV Project - Quick Start Script
# Usage: bash run.sh [command]

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}═══════════════════════════════════════════════════════════╣${NC}"
echo -e "${BLUE}   OKDriver Computer Vision - Quick Start${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════╣${NC}\n"

# Function to print section headers
print_header() {
    echo -e "\n${BLUE}→ $1${NC}\n"
}

# Command: setup
if [ "$1" = "setup" ] || [ "$1" = "" ]; then
    print_header "Running Project Setup"
    python setup.py
fi

# Command: train
if [ "$1" = "train" ]; then
    print_header "Starting Model Training"
    python -c "
from ultralytics import YOLO
import yaml

with open('configs/config.yaml', 'r') as f:
    config = yaml.safe_load(f)

model = YOLO(f'{config[\"model\"][\"name\"]}.pt')
results = model.train(
    data='data/dataset.yaml',
    epochs=config['training']['epochs'],
    batch=config['dataset']['batch_size'],
    imgsz=config['dataset']['image_size'],
    device=0
)
"
fi

# Command: evaluate
if [ "$1" = "evaluate" ]; then
    print_header "Running Comprehensive Evaluation"
    python src/evaluate.py
fi

# Command: infer-image
if [ "$1" = "infer-image" ]; then
    if [ -z "$2" ]; then
        echo "Usage: bash run.sh infer-image <image_path>"
        exit 1
    fi
    print_header "Running Inference on Image: $2"
    python src/inference.py --image "$2" --model models/yolov8_traffic.pt
fi

# Command: infer-video
if [ "$1" = "infer-video" ]; then
    if [ -z "$2" ]; then
        echo "Usage: bash run.sh infer-video <video_path>"
        exit 1
    fi
    print_header "Running Inference on Video: $2"
    python src/inference.py --video "$2" --model models/yolov8_traffic.pt
fi

# Command: notebook
if [ "$1" = "notebook" ]; then
    print_header "Starting Jupyter Notebook"
    jupyter notebook notebooks/
fi

# Command: help
if [ "$1" = "help" ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    echo "Available Commands:"
    echo ""
    echo "  bash run.sh setup              - Setup environment (default)"
    echo "  bash run.sh train              - Train the model"
    echo "  bash run.sh evaluate           - Run evaluation"
    echo "  bash run.sh infer-image <path> - Inference on single image"
    echo "  bash run.sh infer-video <path> - Inference on video"
    echo "  bash run.sh notebook           - Start Jupyter notebook"
    echo "  bash run.sh help               - Show this help message"
    echo ""
fi

echo -e "\n${GREEN}✓ Complete!${NC}\n"
