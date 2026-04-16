# DRIVOX : AI Dashcam for Android

DRIVOX is a high performance AI dashcam application built for the Android ecosystem. It transforms a standard smartphone into a tactical driving instrument, combining real-time computer vision with robust black box recording capabilities.

Designed with the **Operational Materialism** design language, DRIVOX prioritizes high density data, monochromatic clarity, and physical feedback.

---

## 🛰️ Core Capabilities

### 1. Computer Vision Suite (TFLite)
*   **Forward Collision Warning (FCW):** Real time Time to Collision (TTC) estimation using YOLOv8n.
*   **Lane Departure Warning (LDW):** Lateral offset tracking via UFLD lane segmentation.
*   **Speed Sign Recognition:** Dynamic speed limit detection using MobileNetV3 Small.

### 2. Black Box Orchestration
*   **Circular Loop Recording:** Automatic 1 minute MP4 segments with background persistence.
*   **Hard Braking Detection:** IMU monitoring at 50Hz to auto lock clips during sudden deceleration.
*   **Incident Locking:** Critical events are automatically moved to a secure directory with sidecar metadata.

### 3. ROVIX Ecosystem Integration
DRIVOX generates **ROVIX compatible sidecar JSON** files for every incident, including:
*   1Hz GPS Breadcrumbs
*   Object Bounding Boxes (COCO compatible)
*   Device Technical Metadata
*   Model Version Provenance

---

## 🏗️ System Architecture

DRIVOX utilizes a **Dual Isolate Architecture** to ensure that heavy AI inference never compromises HUD responsiveness.

```mermaid
graph TD
    subgraph "Main Isolate (UI Thread)"
        A[HUD Screen] --> B[DrivoxState]
        A --> C[Camera Preview]
        B --> D[Haptic Feedback]
    end

    subgraph "Background Isolate (Foreground Service)"
        E[Task Handler] --> F[Loop Recorder]
        E --> G[Inference Engine]
        E --> H[Sensor Service]
        G --> I[YOLOv8 / Lane Seg]
        H --> J[GPS + IMU 50Hz]
    end

    E -- "addTaskDataCallback" --> B
    F -- "MP4 Segments" --> K[Storage Manager]
    G -- "Sidecar JSON" --> K
```

---

## 🎨 Design Language: Operational Materialism

DRIVOX moves away from soft shadows and rounded corners. It adopts a tactical, instrument first aesthetic:

*   **Typography:** JetBrains Mono for data readouts | IBM Plex Sans for UI labels.
*   **Color Palette:** #0A0A0A (Deep Black) | #1DB954 (Primary Green) | #F5A623 (Warning Amber).
*   **Motion:** Binary snaps (80ms) and linear transitions. No easing curves.
*   **Haptics:** Physical vibration patterns mapped to alert severity.

---

## 🛠️ Technical Stack

*   **Framework:** Flutter 3.22+ (Dart 3.4+)
*   **Native:** Kotlin / Android Camera2 API
*   **Inference:** TensorFlow Lite with NNAPI hardware acceleration
*   **Background:** Android Foreground Services (Persistent Isolate)
*   **Persistence:** SharedPreferences + Scoped File I/O

---

## 🚀 Quick Start

### 1. Requirements
*   Physical Android Device (Android 8.0 / API 26 or higher)
*   Flutter SDK
*   ADB installed and configured

### 2. Setup
```bash
# Clone the repository
git clone https://github.com/Sherin-SEF-AI/DRIVOX.git
cd drivox

# Install dependencies
flutter pub get

# Build and Install on connected device
flutter run -d <your_device_id>
```

### 3. Model Deployment
Actual quantized models must be placed in `assets/models/`:
*   `yolov8n_int8.tflite`
*   `lane_seg_int8.tflite`
*   `speed_sign_int8.tflite`

---

## 📁 Storage Hierarchy

Recorded data is structured for direct ingestion into AI labeling pipelines:

```text
/DRIVOX/
├── loop/
│   ├── seg_20240415_143201.mp4     (Rolling segments)
│   └── seg_20240415_143301.mp4
└── incidents/
    └── INC_UUID_V4/
        ├── clip.mp4                (Locked incident)
        └── metadata.json           (ROVIX Sidecar)
```

---

## ⚖️ License & Attribution

Author: **Sherin Joseph Roy**
Part of the **ROVIX** Autonomous Vehicle Data Ecosystem.

*Professional Instrument. Built for the Road.*
