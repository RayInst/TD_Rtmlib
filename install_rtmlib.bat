@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

echo ============================================================
echo   TD-RTMLib Dependency Installer (CUDA 12 + TensorRT 10)
echo ============================================================
echo.

:: 1. Check Administrator privileges (required when TD is installed under Program Files)
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] Not running as Administrator.
    echo        If TouchDesigner is installed in "C:\Program Files", pip may fail with Access Denied.
    echo        Right-click this file and choose "Run as administrator" if installation fails.
    echo.
)

:: 2. Locate TouchDesigner installation (prefer latest TouchDesigner 2025+ in Program Files, fallback to shortcuts)
set "TD_EXE="
for /f "delims=" %%D in ('dir /b /ad /o-n "C:\Program Files\Derivative\TouchDesigner*" 2^>nul') do (
    if not defined TD_EXE (
        if exist "C:\Program Files\Derivative\%%D\bin\TouchDesigner.exe" (
            set "TD_EXE=C:\Program Files\Derivative\%%D\bin\TouchDesigner.exe"
        )
    )
)

if not defined TD_EXE (
    echo Searching TouchDesigner shortcuts...
    set "LNK_FILE="
    for /f "delims=" %%A in ('dir /s /b "C:\ProgramData\Microsoft\Windows\Start Menu\TouchDesigner*.lnk" 2^>nul') do set "LNK_FILE=%%A"
    if not defined LNK_FILE (
        for /f "delims=" %%A in ('dir /s /b "%AppData%\Microsoft\Windows\Start Menu\TouchDesigner*.lnk" 2^>nul') do set "LNK_FILE=%%A"
    )
    if not defined LNK_FILE (
        for /f "delims=" %%A in ('dir /s /b "%Public%\Desktop\TouchDesigner*.lnk" 2^>nul') do set "LNK_FILE=%%A"
    )
    if not defined LNK_FILE (
        for /f "delims=" %%A in ('dir /s /b "%USERPROFILE%\Desktop\TouchDesigner*.lnk" 2^>nul') do set "LNK_FILE=%%A"
    )
    if defined LNK_FILE (
        for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "(New-Object -ComObject WScript.Shell).CreateShortcut('!LNK_FILE!').TargetPath"`) do set "TD_EXE=%%T"
    )
)

if not defined TD_EXE (
    echo [ERROR] TouchDesigner installation not found.
    echo         Please install TouchDesigner 2025.32460 or newer first, then re-run this script.
    pause
    exit /b 1
)

for %%F in ("%TD_EXE%") do set "TD_DIR=%%~dpF"
set "TD_DIR=%TD_DIR:~0,-1%"
set "PY=%TD_DIR%\python.exe"

if not exist "%PY%" (
    echo [ERROR] Embedded Python not found at: %PY%
    pause
    exit /b 1
)

echo [OK] Found TouchDesigner: %TD_EXE%
echo [OK] Embedded Python    : %PY%
echo.

:: 3. Upgrade pip & remove conflicting CPU-only onnxruntime
echo [1/5] Upgrading pip and removing conflicting CPU onnxruntime...
"%PY%" -m pip install --upgrade pip
"%PY%" -m pip uninstall -y onnxruntime >nul 2>&1

:: 4. Install onnxruntime-gpu (use local wheel if present, otherwise download from PyPI)
echo.
echo [2/5] Installing onnxruntime-gpu...
set "LOCAL_ORT_WHL="
for %%W in ("%~dp0onnxruntime_gpu-*.whl") do set "LOCAL_ORT_WHL=%%~fW"
if defined LOCAL_ORT_WHL (
    echo       Using local wheel: !LOCAL_ORT_WHL!
    "%PY%" -m pip install --no-cache-dir --force-reinstall "!LOCAL_ORT_WHL!"
) else (
    "%PY%" -m pip install --no-cache-dir onnxruntime-gpu
)
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install onnxruntime-gpu. Try running as Administrator.
    pause
    exit /b 1
)

:: 5. Install rtmlib, tqdm, scipy (Hungarian optimal tracking)
echo.
echo [3/5] Installing rtmlib, tqdm, and scipy...
"%PY%" -m pip install --no-cache-dir rtmlib --no-deps
"%PY%" -m pip install --no-cache-dir tqdm scipy
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install Python dependencies.
    pause
    exit /b 1
)

:: 6. Ensure cuDNN 9 is available (auto-install nvidia-cudnn-cu12 if cudnn64_9.dll is not on system PATH)
echo.
echo [4/5] Checking cuDNN 9 runtime (cudnn64_9.dll)...
set "HAS_CUDNN9="
where cudnn64_9.dll >nul 2>&1 && set "HAS_CUDNN9=1"
if exist "%TD_DIR%\cudnn64_9.dll" set "HAS_CUDNN9=1"
if exist "%TD_DIR%\Lib\site-packages\nvidia\cudnn\bin\cudnn64_9.dll" set "HAS_CUDNN9=1"

if defined HAS_CUDNN9 (
    echo [OK] cuDNN 9 already detected. Skipping download.
) else (
    echo       cudnn64_9.dll not found on PATH. Installing nvidia-cudnn-cu12 via pip (~660 MB)...
    "%PY%" -m pip install --no-cache-dir nvidia-cudnn-cu12
    if %errorlevel% neq 0 (
        echo [WARN] Failed to install nvidia-cudnn-cu12. GPU acceleration requires cuDNN 9.
    )
)

:: 7. Self-check verification
echo.
echo [5/5] Verifying installation...
"%PY%" -c "import os, sys; td=os.path.dirname(sys.executable); sp=os.path.join(td,'Lib','site-packages'); pip_cudnn=os.path.join(sp,'nvidia','cudnn','bin'); [os.add_dll_directory(d) for d in (td, pip_cudnn) if os.path.isdir(d)]; trt_ok=all(os.path.exists(os.path.join(td,f)) for f in ('nvinfer_10.dll','nvinfer_plugin_10.dll','nvonnxparser_10.dll')); search_dirs=[pip_cudnn, td]+os.environ.get('PATH','').split(os.pathsep); cudnn_ok=any(os.path.exists(os.path.join(d,'cudnn64_9.dll')) for d in search_dirs if d); import onnxruntime as ort, rtmlib, scipy, cv2, numpy; (ort.preload_dlls(cuda=False, cudnn=True) if (os.path.isdir(pip_cudnn) and hasattr(ort,'preload_dlls')) else None); print('  Python      :', sys.version.split()[0]); print('  ONNXRuntime :', ort.__version__); print('  Providers   :', ort.get_available_providers()); print('  cuDNN 9     :', 'READY' if cudnn_ok else 'MISSING'); print('  TensorRT 10 :', 'READY (built-in TD)' if trt_ok else 'NOT FOUND (TD 2025+ required, will use CUDA)'); print('  SciPy / CV2 :', scipy.__version__, '/', cv2.__version__)"

echo.
echo ============================================================
echo   Installation complete!
echo   Next: Make sure the "models" folder is next to the .toe
echo   file, then open "rtmlib v1.1.toe" in TouchDesigner 2025+.
echo ============================================================
pause
