# OKDriver Computer Vision - Quick Reference Guide

## 🎯 Essential Commands

### Setup & Installation
```bash
# Run setup script
python setup.py

# Install dependencies
pip install -r requirements.txt

# Verify GPU
python -c "import torch; print(torch.cuda.is_available())"
```

### Training
```bash
# Run jupyter notebook
jupyter notebook notebooks/01_model_training.ipynb

# Or run training directly
python -c "
from ultralytics import YOLO
model = YOLO('yolov8m.pt')
results = model.train(data='data/dataset.yaml', epochs=100, device=0)
"
```

### Inference
```bash
# Single image
python src/inference.py --image test.jpg --model models/yolov8_traffic.pt

# Single video
python src/inference.py --video dashcam.mp4 --output results/ --model models/yolov8_traffic.pt

# Batch processing
for file in data/test/*.jpg; do
  python src/inference.py --image "$file"
done
```

### Evaluation
```bash
# Full evaluation report
python src/evaluate.py

# Custom metrics
python -c "
from src.metrics import ObjectDetectionMetrics
metrics = ObjectDetectionMetrics()
# ... add predictions and ground truths ...
print(metrics.calculate_precision_recall())
"
```

### Mobile Optimization
```python
from src.mobile_optimization import ModelOptimizer

optimizer = ModelOptimizer()
model = ... # your model

# Quantize
quantized = optimizer.quantize_model(model)

# Export formats
optimizer.export_onnx(model, 'model.onnx')
optimizer.export_tflite(model, 'model.tflite')
```

## 📊 Key Files Overview

| File | Purpose | Key Functions |
|------|---------|---|
| `01_model_training.ipynb` | Complete training | Full workflow |
| `src/inference.py` | Real-time detection | `ViolationDetector.detect_frame()` |
| `src/metrics.py` | Evaluation metrics | `ObjectDetectionMetrics.calculate_map()` |
| `src/utils.py` | Helper functions | Image loading, preprocessing |
| `src/evaluate.py` | Full evaluation | Comprehensive report generation |
| `src/mobile_optimization.py` | Mobile tools | Quantization, pruning, export |

## ⚙️ Configuration Quick Reference

Edit `configs/config.yaml`:

```yaml
# Model variant
model.name: "yolov8m"      # options: yolov8n, s, m, l, x

# Training
training.epochs: 100        # More = better, but slower
training.learning_rate: 0.001
training.batch_size: 16     # Reduce if OOM
training.patience: 15       # Early stopping

# Data
dataset.image_size: 640     # Input resolution
dataset.batch_size: 16      # Training batch
```

## 🔍 Troubleshooting Quick Fixes

| Issue | Solution |
|-------|----------|
| CUDA Out of Memory | Reduce batch_size, use smaller model (yolov8n) |
| Slow Training | Use GPU with proper CUDA setup, check batch_size |
| Low Accuracy | Use larger dataset, increase epochs, fine-tune |
| Import Errors | Run `pip install -r requirements.txt` again |
| Model Not Found | Check path, ensure model downloaded |

## 📈 Expected Metrics

**Good Performance Targets:**
- mAP50: > 0.75
- Precision: > 0.80
- Recall: > 0.75
- F1-Score: > 0.77

**Excellent Performance:**
- mAP50: > 0.82
- Precision: > 0.85
- Recall: > 0.80
- F1-Score: > 0.82

## 🚀 Optimization Trade-offs

| Technique | Speed | Accuracy | Size |
|-----------|-------|----------|------|
| Quantization | ++++ | ++ | ++++++ |
| Pruning | +++ | ++ | ++++ |
| Distillation | ++++ | +++ | ++++ |
| Smaller Model | ++++++ | ++ | ++++++ |

## 📱 Mobile Deployment Checklist

- [ ] Model quantized (INT8)
- [ ] Converted to target format (ONNX/TFLite/CoreML)
- [ ] Size < 50 MB verified
- [ ] Latency tested on device
- [ ] Accuracy acceptable after optimization
- [ ] Power consumption acceptable
- [ ] Threading/batching configured
- [ ] Error handling implemented
- [ ] Logging configured
- [ ] A/B testing setup

## 🎯 Performance Benchmarks

**GPU Performance (RTX 3090):**
- Inference: 8-35 ms per frame (depending on model)
- Training: ~2 hours for 100 epochs
- FPS: 28+ fps

**CPU Performance (i9-11900K):**
- Inference: 45+ ms per frame
- FPS: 22 fps

**Mobile Performance:**
- iPhone 14: 50 ms, 20 fps
- Snapdragon 888: 70 ms, 14 fps

## 💾 Storage Requirements

- Dataset: 10-20 GB (depends on size)
- Models: 50-100 MB each
- Outputs: 1-5 GB (depends on logging level)
- Total: 20-50 GB recommended

## 🔐 Best Practices

1. **Always** use `torch.no_grad()` during inference
2. **Always** validate on separate test set
3. **Always** log metrics and save models
4. **Always** use version control
5. **Never** hardcode paths - use config files
6. **Never** train on test data
7. **Never** skip data validation

## 📞 Getting Help

**Error in Training?**
1. Check GPU memory (nvidia-smi)
2. Verify data format
3. Check config.yaml settings
4. Look at logs in outputs/

**Error in Inference?**
1. Verify model path exists
2. Check input image format
3. Ensure image dimensions are valid
4. Try with sample image first

**Accuracy Issues?**
1. Increase dataset size
2. Fine-tune on relevant data
3. Increase epochs
4. Try larger model variant
5. Check data augmentation

## 📚 Additional Resources

- [Ultralytics YOLOv8 Docs](https://docs.ultralytics.com/)
- [PyTorch Docs](https://pytorch.org/docs/)
- [BDD100K Dataset](https://bdd-data.berkeley.edu/)

---

**Quick Tip**: For faster iteration, start with yolov8n (nano) for testing, then switch to yolov8m (medium) for production.

