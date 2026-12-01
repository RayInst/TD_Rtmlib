# TD_Rtmlib

**Real-time Multi-Person Detection & Pose Estimation for TouchDesigner (v1.1)**

[English](#english) | [中文说明](#中文说明)

<img width="1617" height="758" alt="TD_Rtmlib Preview" src="https://github.com/user-attachments/assets/278ab320-70f8-4e82-8015-deb816e19d1f" />

---

<a id="english"></a>
## English

### What's New in v1.1
- **Locked 60 FPS Smooth Playback**: New async inference mode with automatic frame-delay video synchronization keeps TouchDesigner running smoothly at 60 FPS with skeletons tightly aligned to the video.
- **TensorRT 10 FP16 Acceleration**: Automatically leverages TouchDesigner 2025's built-in TensorRT 10 runtime for significantly higher throughput. Switching models starts instantly with zero UI freeze while optimized engines build quietly in the background.
- **Native Full-Resolution Vector Skeletons**: Crisp, anti-aliased skeletons, keypoints, bounding boxes, and Track IDs rendered natively at your source resolution (1080p / 4K+).
- **More Stable Multi-Person Tracking**: Upgraded **ByteTrack + Re-ID** tracker combines motion prediction with clothing appearance matching so IDs stay consistent through fast running, turning, and brief occlusions.
- **Redesigned Parameter UI**: Cleanly organized into `Model`, `Performance`, and `Output` pages with live telemetry (`Inference Time`, `Inference FPS`, `Measured Lag`, `Detected Count`, `Active Backend`).
- **Free Trial Mode**: Test full GPU inference and live 60 FPS skeleton overlay directly on your video without a license key. Activate a license to unlock **CHOP / SOP / POP** data outputs and additional visual output modes.

---

### Requirements
- **OS**: Windows 10 / 11 (64-bit)
- **TouchDesigner**: **2025.32460 or newer** (recommended — includes built-in CUDA 12 & TensorRT 10 libraries)
- **GPU**: NVIDIA GeForce RTX / Quadro GPU with an up-to-date NVIDIA Driver *(CPU mode is also supported if no NVIDIA GPU is available)*
- **Python**: Python 3.11 (built into TouchDesigner)

---

### Quick Start

#### 1. Download Model Files
Download the pre-trained ONNX model package:
- **[Google Drive Model Package](https://drive.google.com/file/d/1UElfp2XPD-svQZzmWGykzhOd1CKug74h/view?usp=sharing)**

Extract the ZIP archive and place the `models/` folder next to `rtmlib v1.1.toe`:

```text
TD_Rtmlib/
├── rtmlib v1.1.toe
├── install_rtmlib.bat
└── models/
    ├── rtmdet/
    └── rtmpose/
```

> **Tip**: If moving the folder to a computer with a different GPU model, delete any `models/.trt_cache*` folder so TensorRT rebuilds an engine optimized for the new GPU.

#### 2. Install TouchDesigner 2025+
Install **TouchDesigner 2025.32460+** (and ensure your NVIDIA GPU driver is up to date). Launch TouchDesigner once and close it.

#### 3. Run the One-Click Installer
**Right-click** `install_rtmlib.bat` and select **"Run as administrator"**.

The script automatically locates TouchDesigner's embedded Python, removes any conflicting CPU-only `onnxruntime`, installs `onnxruntime-gpu`, `rtmlib`, `tqdm`, `scipy`, automatically installs **cuDNN 9 (`nvidia-cudnn-cu12`)** if not already present on your PC, and verifies the setup at the end.

> **Manual / Offline GPU Option**: If your PC has no internet access, install CUDA 12 + cuDNN 9.21.1 manually and copy the cuDNN `bin` DLLs (`cudnn*64_9.dll`) into your CUDA `bin` directory or `TouchDesigner\bin\`.

#### 4. Launch the Project
Open **`rtmlib v1.1.toe`** in TouchDesigner 2025+.
- **Trial Mode**: Works immediately on the video overlay so you can preview tracking quality and performance before activation (CHOP / SOP outputs are disabled in Trial Mode).
- **Full Version**: Open the **`License`** page on `td_rtmlib` to activate your key and unlock CHOP / SOP / POP outputs and all output modes.
- **Website & License**: [https://www.r1gy.com/product/td-rtmlib/](https://www.r1gy.com/product/td-rtmlib/)

> **First-Run Note (TensorRT)**: The very first time you select a new model under `TensorRT (FP16 - Fastest)`, tracking begins immediately via CUDA while a background process compiles the TensorRT engine (~15–25 s), then seamlessly upgrades to TensorRT FP16 and caches it for fast future launches.

---

<a id="中文说明"></a>
## 中文说明

### v1.1 更新亮点
- **满帧 60 FPS 丝滑运行**：全新异步推理与画面自动帧差同步功能，让 TouchDesigner 稳锁 60 FPS 且骨架与人物严丝合缝。
- **TensorRT 10 FP16 硬件加速**：自动调用 TouchDesigner 2025 内置的 TensorRT 10 引擎大幅提升速度；切换模型秒速出画面不卡死，优化引擎在后台静默编译完成后自动无感切换。
- **原生高清矢量骨架渲染**：在原画分辨率（1080p / 4K+）上直接渲染锐利抗锯齿的骨骼线条、描边关节点、检测框与编号，告别低清放大锯齿。
- **更稳的多人追踪 ID**：全新 **ByteTrack + 外观 Re-ID** 追踪器，结合运动预测与衣着外观特征，跑动、转身与短暂遮挡错位后都能稳稳找回原 ID。
- **全新清晰参数面板**：重整为 `Model` / `Performance` / `Output` 三个功能页，内置实时耗时、推理帧率、帧差与后端状态监控，支持未激活时提前自由调参。
- **新增免费试用模式（Trial Mode）**：未激活授权即可在原画面上直接体验完整 GPU 推理与 60 FPS 骨架叠加效果；激活授权后解锁 **CHOP / SOP / POP** 数据输出及纯骨架等全部输出模式。

---

### 运行环境要求
- **操作系统**：Windows 10 / 11（64 位）
- **TouchDesigner**：**2025.32460 或更高版本**（推荐，已原生内置 CUDA 12 与 TensorRT 10 运行库）
- **显卡**：NVIDIA GeForce RTX / Quadro 系列独立显卡及新版驱动 *（无 NVIDIA 独显时也可切换至 CPU 模式运行）*
- **Python**：Python 3.11（TouchDesigner 内置）

---

### 快速开始

#### 1. 下载模型文件
从下方链接下载预训练 ONNX 模型包：
- **[Google Drive 模型包下载](https://drive.google.com/file/d/1UElfp2XPD-svQZzmWGykzhOd1CKug74h/view?usp=sharing)**

将压缩包解压，确保 `models/` 目录与 `rtmlib v1.1.toe` 位于同一文件夹下：

```text
TD_Rtmlib/
├── rtmlib v1.1.toe
├── install_rtmlib.bat
└── models/
    ├── rtmdet/
    └── rtmpose/
```

> **提示**：将工程拷贝到不同型号显卡的新电脑时，请删除 `models/.trt_cache*` 缓存目录，首次运行会自动为新显卡重新生成专属引擎缓存。

#### 2. 安装 TouchDesigner 2025+
安装 **TouchDesigner 2025.32460+** 并确保已更新 NVIDIA 显卡驱动，先打开一次 TouchDesigner 再关闭。

#### 3. 一键安装依赖
**右键点击** `install_rtmlib.bat`，选择 **“以管理员身份运行”**。

脚本会自动定位 TouchDesigner 内置 Python、清理冲突的 CPU 版 `onnxruntime`、安装 `onnxruntime-gpu`、`rtmlib`、`tqdm`、`scipy`，并在检测到系统缺少 **cuDNN 9** 时自动安装 `nvidia-cudnn-cu12`（无需手动下载配置 CUDA Toolkit），最后自动运行环境自检。

> **离线/手动配置方式**：若目标电脑无网络连接，可手动安装 CUDA 12 与 cuDNN 9.21.1，并将 cuDNN 的 `bin` 目录下 `cudnn*64_9.dll` 拷贝至 CUDA `bin` 目录或 `TouchDesigner\bin\` 中。

#### 4. 打开项目运行
使用 TouchDesigner 2025+ 打开 **`rtmlib v1.1.toe`**：
- **试用模式**：未激活前可直接开启 `Active` 在原画面上实时预览 60 FPS 推理与骨架效果（试用态不输出 CHOP / SOP 数据）。
- **激活完整版**：选中 `td_rtmlib` 组件，切至 **`License`** 页面点击激活授权，即可解锁完整的 CHOP / SOP / POP 数据输出与全部输出模式。
- **产品官网与授权**：[https://www.r1gy.com/product/td-rtmlib/](https://www.r1gy.com/product/td-rtmlib/)

> **首次运行提示（TensorRT）**：在 `TensorRT (FP16 - Fastest)` 模式下首次选用某个新模型时，会先通过 CUDA 瞬间启动推理（零卡顿），同时在后台静默编译 TensorRT 引擎（约 15–25 秒），编完后自动热切换至 TensorRT FP16 并持久化缓存，后续打开均秒速加载。
