@echo off
echo Building Windows 64-bit Assembly Program...
echo.

REM Check if NASM is available
where nasm >nul 2>nul
if %errorlevel% neq 0 (
    echo ERROR: NASM not found!
    echo Please install NASM from https://www.nasm.us/
    echo.
    pause
    exit /b 1
)

echo Using NASM version:
nasm -v
echo.

echo Assembling random_generator_win.asm...
nasm -f win64 random_generator_win.asm -o random_generator_win.obj
if %errorlevel% neq 0 (
    echo ERROR: Assembly failed!
    echo.
    pause
    exit /b 1
)

echo.
echo Linking random_generator_win.obj...
link /subsystem:console random_generator_win.obj /out:random_generator_win.exe
if %errorlevel% neq 0 (
    echo ERROR: Linking failed!
    echo.
    pause
    exit /b 1
)

echo.
echo Build successful! Executable: random_generator_win.exe
echo.
echo To run the program:
echo   random_generator_win.exe
echo.
echo Build complete!
pause
