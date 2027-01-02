@echo off
rem v42 = official v0.3.x (3K Bin OG/HS4K 25-30p/col7 hybrid) + v39 label/clamp spec + 120p gate
setlocal
set ZIG=D:\Program Files\zig\zig.exe
set INC=-isystem "D:\Program Files\zig\lib\libc\include\aarch64-linux-gnu" -isystem "D:\Program Files\zig\lib\libc\include\generic-glibc" -isystem "D:\Program Files\zig\lib\libc\include\aarch64-linux-any" -isystem "D:\Program Files\zig\lib\libc\include\any-linux-any"
set INCORE=-target aarch64-linux-gnu.2.17 -shared -nostdlib -ffreestanding -fno-builtin -mno-outline-atomics -fno-stack-protector -fPIC -fvisibility=hidden -O2
set T=%~dp0.
set SRC=%T%\src
set INCMD=-I %T%\vendor\patch -I %T%\vendor\sdk -I %T%\vendor\modules\menu_ui -I %SRC%
"%ZIG%" cc %INCORE% %INC% %INCMD% -c "%SRC%\pilot_video_modes.c" -o "%T%\v1.o"
if errorlevel 1 goto fail
"%ZIG%" cc %INCORE% %INC% %INCMD% -c "%SRC%\video_mode_patches.c" -o "%T%\v2.o"
if errorlevel 1 goto fail
"%ZIG%" cc %INCORE% %INC% %INCMD% -c "%SRC%\og_playback.c" -o "%T%\v3.o"
if errorlevel 1 goto fail
"%ZIG%" cc %INCORE% %INC% %INCMD% -c "%SRC%\og_ddx.c" -o "%T%\v4.o"
if errorlevel 1 goto fail
"%ZIG%" cc %INCORE% %INC% -c "%T%\clear_cache_shim.c" -o "%T%\v5.o"
if errorlevel 1 goto fail
"%ZIG%" cc %INCORE% "-Wl,-soname,pilot_video_modes.so" "-Wl,--build-id=none" -o "%T%\pilot_video_modes.so" "%T%\v1.o" "%T%\v2.o" "%T%\v3.o" "%T%\v4.o" "%T%\v5.o"
if errorlevel 1 goto fail
echo BUILD OK
python "%~dp0verify_so.py" "%T%\pilot_video_modes.so"
exit /b 0
:fail
echo BUILD FAILED
exit /b 1