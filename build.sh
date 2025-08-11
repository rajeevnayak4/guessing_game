#!/bin/bash
echo "Building macOS 64-bit Assembly Program..."
echo

# Check if NASM is installed
if ! command -v nasm &> /dev/null; then
    echo "ERROR: NASM (Netwide Assembler) is not installed or not in PATH"
    echo "Please install NASM using one of these methods:"
    echo "1. Homebrew: brew install nasm"
    echo "2. MacPorts: sudo port install nasm"
    echo "3. Download from: https://www.nasm.us/"
    echo
    exit 1
fi

# Check NASM version
echo "Using NASM version:"
nasm -v
echo

# Assemble with NASM for macOS
echo "Assembling random_generator.asm..."
nasm -f macho64 random_generator.asm -o random_generator.o
if [ $? -ne 0 ]; then
    echo "ERROR: Assembly failed!"
    exit 1
fi

# Find the System library path
SYSTEM_LIB_PATH=$(xcrun --show-sdk-path 2>/dev/null)
if [ $? -eq 0 ] && [ -n "$SYSTEM_LIB_PATH" ]; then
    SYSTEM_LIB_PATH="$SYSTEM_LIB_PATH/usr/lib"
else
    # Fallback for older macOS versions
    SYSTEM_LIB_PATH="/usr/lib"
fi

echo "Using System library path: $SYSTEM_LIB_PATH"

# Link with macOS linker
echo "Linking random_generator.o..."
ld -macosx_version_min 10.15.0 -L"$SYSTEM_LIB_PATH" -lSystem -o random_generator random_generator.o
if [ $? -ne 0 ]; then
    echo "Trying alternative linking method..."
    ld -macosx_version_min 10.15.0 -o random_generator random_generator.o
    if [ $? -ne 0 ]; then
        echo "ERROR: Linking failed!"
        exit 1
    fi
fi

echo
echo "Build successful! Executable: random_generator"
echo
echo "To run the program:"
echo "  ./random_generator"
echo

# Clean up object file
rm -f random_generator.o

echo "Build complete!" 