#!/usr/bin/env python
"""
Setup script for OKDriver Computer Vision Project
Installs dependencies and initializes project structure
"""

import os
import sys
import subprocess
from pathlib import Path

def run_command(cmd, description=""):
    """Run shell command and return status"""
    if description:
        print(f"\n{'='*70}")
        print(f"➤ {description}")
        print('='*70)
    
    try:
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
        if result.returncode == 0:
            print(f"✓ Success: {description}")
            return True
        else:
            print(f"✗ Error: {description}")
            print(result.stderr)
            return False
    except Exception as e:
        print(f"✗ Exception: {str(e)}")
        return False

def setup_project():
    """Complete project setup"""
    
    print("""
    ╔═══════════════════════════════════════════════════════════════════╗
    ║          OKDriver Computer Vision - Project Setup                  ║
    ╚═══════════════════════════════════════════════════════════════════╝
    """)
    
    # Get project root
    project_root = Path(__file__).parent
    
    # Step 1: Create directories
    print("\n1️⃣ Creating project directories...")
    directories = [
        'data/images/train',
        'data/images/val',
        'data/images/test',
        'data/labels/train',
        'data/labels/val',
        'data/labels/test',
        'models',
        'outputs',
        'logs'
    ]
    
    for dir_path in directories:
        full_path = project_root / dir_path
        full_path.mkdir(parents=True, exist_ok=True)
        print(f"  ✓ {dir_path}")
    
    # Step 2: Install dependencies
    print("\n2️⃣ Installing Python dependencies...")
    success = run_command(
        f"{sys.executable} -m pip install -r requirements.txt",
        "Installing packages from requirements.txt"
    )
    
    if not success:
        print("⚠️  Some packages failed to install. Continuing...")
    
    # Step 3: Verify GPU support
    print("\n3️⃣ Checking GPU support...")
    try:
        import torch
        if torch.cuda.is_available():
            print(f"  ✓ CUDA available!")
            print(f"    GPU: {torch.cuda.get_device_name(0)}")
            print(f"    CUDA Version: {torch.version.cuda}")
        else:
            print("  ⚠️  CUDA not available. Using CPU mode.")
    except ImportError:
        print("  ⚠️  PyTorch not installed. Please check installation.")
    
    # Step 4: Download pre-trained model
    print("\n4️⃣ Downloading pre-trained YOLOv8 model...")
    try:
        from ultralytics import YOLO
        model_names = ['yolov8n.pt', 'yolov8s.pt', 'yolov8m.pt']
        
        for model_name in model_names:
            print(f"  ↻ Loading {model_name}...")
            YOLO(model_name)
            print(f"  ✓ {model_name} ready")
    except Exception as e:
        print(f"  ⚠️  Could not download models: {str(e)}")
    
    # Step 5: Create sample configuration
    print("\n5️⃣ Verifying configuration files...")
    config_file = project_root / 'configs' / 'config.yaml'
    if config_file.exists():
        print(f"  ✓ config.yaml found")
    else:
        print("  ⚠️  config.yaml not found")
    
    # Step 6: Test imports
    print("\n6️⃣ Testing critical imports...")
    test_imports = {
        'torch': 'PyTorch',
        'cv2': 'OpenCV',
        'ultralytics': 'Ultralytics YOLOv8',
        'numpy': 'NumPy',
        'pandas': 'Pandas',
        'sklearn': 'Scikit-learn'
    }
    
    for module_name, display_name in test_imports.items():
        try:
            __import__(module_name)
            print(f"  ✓ {display_name}")
        except ImportError:
            print(f"  ✗ {display_name} - not installed")
    
    # Summary
    print("""
    ╔═══════════════════════════════════════════════════════════════════╗
    ║                    SETUP COMPLETE!                                ║
    ╚═══════════════════════════════════════════════════════════════════╝
    
    📚 Next Steps:
    1. Review configs/config.yaml and adjust settings
    2. Prepare your dataset in data/ directory
    3. Run training: jupyter notebook notebooks/01_model_training.ipynb
    4. Run inference: python src/inference.py --image <path>
    
    📖 Documentation:
    - README.md - Project overview
    - DEPLOYMENT_GUIDE.md - Mobile deployment
    - notebooks/02_inference_demo.md - Inference examples
    
    💡 Tips:
    - Use YOLOv8n for faster inference
    - Use YOLOv8m for better accuracy
    - Check GPU availability before training
    - Always validate on test set
    
    🆘 Troubleshooting:
    - CUDA errors: Update your nvidia driver
    - Memory errors: Reduce batch_size in config.yaml
    - Import errors: Run pip install -r requirements.txt again
    
    ═══════════════════════════════════════════════════════════════════
    """)

if __name__ == '__main__':
    setup_project()
