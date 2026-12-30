@echo off
rem Build pilot_canvas.so = official v0.5.0 + mon_widget restored (two-gather build)
rem mon_widget is in upstream source but excluded from their build.sh SRCS; we
rem compile it and re-wire init/tick in pilot_canvas.c.
setlocal enabledelayedexpansion
set ZIG=D:\Program Files\zig\zig.exe
set INC=-isystem "D:\Program Files\zig\lib\libc\include\aarch64-linux-gnu" -isystem "D:\Program Files\zig\lib\libc\include\generic-glibc" -isystem "D:\Program Files\zig\lib\libc\include\aarch64-linux-any" -isystem "D:\Program Files\zig\lib\libc\include\any-linux-any"
set INCORE=-target aarch64-linux-gnu.2.17 -shared -nostdlib -ffreestanding -fno-builtin -mno-outline-atomics -fno-stack-protector -fPIC -fvisibility=hidden -O2
set T=%~dp0.
set M=%T%\modules\pilot_canvas
set INCMD=-I %T%\patch -I %T%\sdk -I %T%\modules\menu_ui -I %M%
set OBJS=
for %%s in (pilot_canvas.c canvas_target.c canvas_core.c canvas_text.c canvas_panel.c canvas_layout.c canvas_cp_sensors.c canvas_scope_widget.c canvas_scope_raster.c canvas_scope_trace.c canvas_focal_widget.c canvas_status_widget.c canvas_focus_distance_widget.c canvas_texture_overlay.c canvas_shutter_input.c canvas_mon_widget.c) do (
  "%ZIG%" cc %INCORE% %INC% %INCMD% -c "%M%\%%s" -o "%T%\%%~ns.o"
  if errorlevel 1 goto fail
  set OBJS=!OBJS! "%T%\%%~ns.o"
)
"%ZIG%" cc %INCORE% %INC% %INCMD% -c "%M%\targets\target_a6700.c" -o "%T%\target_a6700.o"
if errorlevel 1 goto fail
"%ZIG%" cc %INCORE% %INC% %INCMD% -c "%M%\targets\target_a7c2.c" -o "%T%\target_a7c2.o"
if errorlevel 1 goto fail
set OBJS=%OBJS% "%T%\target_a6700.o" "%T%\target_a7c2.o"
"%ZIG%" cc %INCORE% "-Wl,-soname,pilot_canvas.so" "-Wl,--build-id=none" -o "%T%\pilot_canvas.so" %OBJS%
if errorlevel 1 goto fail
echo BUILD OK
python "%~dp0verify_so.py" "%T%\pilot_canvas.so"
exit /b 0
:fail
echo BUILD FAILED
exit /b 1