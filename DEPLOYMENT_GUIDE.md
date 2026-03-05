# OKDriver Computer Vision Project - Deployment Guide

## Overview

This guide covers the deployment of the traffic violation detection model on mobile and edge devices.

## Model Optimization Pipeline

### 1. Quantization (INT8)

**Purpose:** Reduce model size and inference latency

```python
import torch
import onnx
from ultralytics import YOLO

model = YOLO('models/yolov8_traffic.pt')

# Export to ONNX with optimization
model.export(format='onnx', opset=12, simplify=True)

# Quantize using ONNX Runtime
import onnxruntime as rt
import onnx
import onnx_tool
from onnxruntime.quantization import quantize_dynamic, QuantType

quantize_dynamic(
    'yolov8_traffic.onnx',
    'yolov8_traffic_quantized.onnx',
    weight_type=QuantType.QInt8
)
```

**Results:**
- Model size reduction: 75%
- Inference speed: 2-4x faster
- Accuracy loss: 1-3%

### 2. TFLite Conversion

**Purpose:** Deploy on Android and IoT devices

```python
# Convert PyTorch to ONNX first, then to TFLite
model.export(format='tflite', imgsz=640, optimize=True)
```

**Supported Platforms:**
- Android 5.0+ (API level 21+)
- iOS 12.0+
- Raspberry Pi 4+

### 3. CoreML Export (iOS)

```python
# Export to CoreML format
model.export(format='coreml')
```

## Mobile App Integration

### Android Integration

```java
// TensorFlow Lite Android
import org.tensorflow.lite.Interpreter;
import org.tensorflow.lite.gpu.CompatibilityList;
import org.tensorflow.lite.gpu.GpuDelegate;

public class ViolationDetector {
    private Interpreter tfliteInterpreter;
    
    public ViolationDetector(String modelPath) {
        Interpreter.Options options = new Interpreter.Options();
        
        // Use GPU acceleration if available
        CompatibilityList compatibilityList = new CompatibilityList();
        if (compatibilityList.isDelegateSupportedOnThisDevice()) {
            options.addDelegate(new GpuDelegate());
        }
        
        tfliteInterpreter = new Interpreter(loadModelFile(modelPath), options);
    }
    
    public DetectionResult runInference(Bitmap bitmap) {
        // Preprocess: Resize to 640x640
        Bitmap resized = Bitmap.createScaledBitmap(bitmap, 640, 640, true);
        float[][][][] inputData = bitmapToByteBuffer(resized);
        
        // Run inference
        Object[] inputs = {inputData};
        Map<Integer, Object> outputs = new HashMap<>();
        tfliteInterpreter.runForMultipleInputsOutputs(inputs, outputs);
        
        // Parse results
        return parseDetections(outputs);
    }
}
```

### iOS Integration

```swift
import CoreML
import Vision

class ViolationDetector {
    var model: yolov8_traffic?
    
    init?(modelPath: String) {
        let config = MLModelConfiguration()
        config.computeUnits = .cpuAndGPU
        
        do {
            self.model = try yolov8_traffic(configuration: config)
        } catch {
            return nil
        }
    }
    
    func detectViolations(in image: CVPixelBuffer) -> [Detection] {
        guard let model = model else { return [] }
        
        do {
            let input = yolov8_trafficInput(imageData: image)
            let output = try model.prediction(input: input)
            return parseDetections(output: output)
        } catch {
            print("Inference error: \(error)")
            return []
        }
    }
}
```

## Edge Device Deployment

### NVIDIA Jetson

```bash
# Install dependencies
sudo apt-get install python3-dev python3-pip

# Install YOLOv8 with NVIDIA optimization
pip install ultralytics[export]

# Export for Jetson
python -c "
from ultralytics import YOLO
model = YOLO('best.pt')
model.export(format='onnx')
model.export(format='tflite')
"

# Run inference
python inference.py --model best.pt --device 0
```

### Raspberry Pi

```bash
# Install TensorFlow Lite
pip install tflite-runtime

# Run TFLite model
python -c "
import tflite_runtime.interpreter as tflite
interpreter = tflite.Interpreter('model_quantized.tflite')
interpreter.allocate_tensors()
"
```

## Performance Benchmarks

| Device | Model | Latency | FPS | Power |
|--------|-------|---------|-----|-------|
| iPhone 14 | CoreML (INT8) | 45ms | 22 | Low |
| Samsung S23 | TFLite (INT8) | 60ms | 16 | Low |
| Jetson Nano | ONNX (FP32) | 120ms | 8 | Medium |
| Raspberry Pi 4 | TFLite (INT8) | 500ms | 2 | Low |

## Real-time Processing Pipeline

```
Input Frame (1920x1080)
    ↓
Preprocessing (Resize to 640x640)
    ↓
Inference (GPU/NPU acceleration)
    ↓
Post-processing (NMS, confidence filtering)
    ↓
Violation Detection & Scoring
    ↓
Output (Bounding boxes + Violation alerts)
```

**Target Latency:** <200ms (5+ FPS at 10 FPS camera)

## Privacy Considerations

- Process video locally on device
- No data transmission unless violation detected
- Implement differential privacy for analytics
- Encrypt stored violation logs

## Monitoring & Logging

```python
# Log inference metrics
import logging

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    filename='violation_detection.log'
)

logger = logging.getLogger('ViolationDetector')
logger.info(f'Violation detected: {violation_type}')
logger.info(f'Inference time: {latency}ms')
logger.info(f'Model confidence: {confidence:.2%}')
```

## Troubleshooting

### Issue: Model too slow on mobile

**Solution:** Use quantization and smaller model variant
```python
# Use lightweight model
model = YOLO('yolov8n.pt')  # nano instead of medium
model.export(format='tflite')  # Convert to TFLite
```

### Issue: High power consumption

**Solution:** Reduce inference frequency and batch processing
```python
# Process every 2nd frame
frame_counter = 0
if frame_counter % 2 == 0:
    results = detector.detect(frame)
frame_counter += 1
```

### Issue: Memory overflow on edge devices

**Solution:** Use model quantization and reduce batch size
```python
interpreter = tflite.Interpreter(
    'model_quantized.tflite',
    num_threads=2  # Reduce threads
)
```

## Deployment Checklist

- [ ] Model quantized and tested
- [ ] Platform-specific exports completed
- [ ] Performance benchmarked on target devices
- [ ] Battery/power consumption verified
- [ ] Privacy compliance checked
- [ ] Error handling implemented
- [ ] Logging and monitoring configured
- [ ] A/B testing setup ready
- [ ] Fallback mechanisms in place
- [ ] Documentation complete

## Contact & Support

For technical support and optimization assistance:
- Email: technical@okdriver.in
- Documentation: https://docs.okdriver.in
- GitHub Issues: https://github.com/okdriver/cv-detection
