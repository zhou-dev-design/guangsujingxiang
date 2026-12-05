@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"

echo [1/4] 安装依赖...
python -m pip install --upgrade pip
python -m pip install -r requirements.txt pyinstaller
if errorlevel 1 goto :fail

for /f "usebackq delims=" %%i in (`python -c "import os,PySide6; print(os.path.dirname(PySide6.__file__))"`) do set "PYSIDE_DIR=%%i"
if not defined PYSIDE_DIR (
  echo 找不到 PySide6 安装目录。
  goto :fail
)

set "SHIBOKEN_DIR=%PYSIDE_DIR%\..\shiboken6"
set "PATH=%PYSIDE_DIR%;%SHIBOKEN_DIR%;%PATH%"
set "PLUGINS=%PYSIDE_DIR%\plugins"
if not exist "%PLUGINS%\platforms\qwindows.dll" (
  echo 找不到 Qt 平台插件：%PLUGINS%\platforms\qwindows.dll
  goto :fail
)

echo [2/4] 打包单文件 EXE（含后台命令行模式）...
python -m PyInstaller --noconfirm --clean --onefile --windowed --noupx ^
  --runtime-hook rthook_pyside_dlls.py ^
  --add-binary "%PLUGINS%\platforms\*;PySide6\plugins\platforms" ^
  --add-binary "%PLUGINS%\imageformats\*;PySide6\plugins\imageformats" ^
  --add-binary "%PLUGINS%\iconengines\*;PySide6\plugins\iconengines" ^
  --add-binary "%PLUGINS%\styles\*;PySide6\plugins\styles" ^
  --add-binary "%PLUGINS%\platforminputcontexts\*;PySide6\plugins\platforminputcontexts" ^
  --name LightMirror-Desktop-2.4.22 ^
  --icon assets\lightmirror.ico ^
  --version-file version_info.txt ^
  --distpath dist --workpath build --specpath . ^
  lightmirror.py
if errorlevel 1 goto :fail

echo [3/4] 完成：dist\LightMirror-Desktop-2.4.22.exe
echo.
pause
exit /b 0

:fail
echo.
echo 构建失败，请检查上面的报错。
pause
exit /b 1
