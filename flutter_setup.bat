@echo off

echo Starting Flutter components build...

rem Control switch for harfbuzz copying (true/false)
set "COPY_HARFBUZZ=false"

rem Store current directory
set "CURRENT_DIR=%cd%"

rem Change to engine\src directory
echo Changing to engine\src directory...
cd /d "%~dp0engine\src" 2>nul
if errorlevel 1 (
    echo Error: Cannot change to engine\src directory
    cd /d "%CURRENT_DIR%"
    exit /b 1
)

rem Copy harfbuzz directory from source to target location if switch is true
if "%COPY_HARFBUZZ%"=="true" (
    set "SOURCE_DIR=E:\src\08_flutter-repo\engine\src\third_party\harfbuzz"
    set "TARGET_DIR=E:\src\08_flutter-repo\flutter-1\engine\src\third_party\harfbuzz"
    
    echo Copying harfbuzz directory from %SOURCE_DIR% to %TARGET_DIR%...
    
    rem Clean target directory if it exists
    if exist "%TARGET_DIR%" (
        echo Cleaning destination harfbuzz directory...
        call rmdir /s /q "%TARGET_DIR%"
    )
    
    REM Create destination directories if they don't exist
    call mkdir "%TARGET_DIR%" 2>nul
    
    rem Copy files from source to target
    call xcopy "%SOURCE_DIR%\*" "%TARGET_DIR%\" /e /i /h /y
    echo harfbuzz directory copied successfully
) else (
    echo Skipping harfbuzz directory copy as configured
)

rem Delete out directory to ensure clean build
echo Deleting out directory...
if exist "out" (
    call rm -rf "out"
    if %ERRORLEVEL% neq 0 (
        echo Warning: Cannot delete out directory, insufficient permissions or files in use
        pause
    ) else (
        echo out directory deleted successfully
    )
)

rem Execute first command: Generate build files
echo Executing: python ./flutter/tools/gn --unoptimized
call python ./flutter/tools/gn --unoptimized
if %ERRORLEVEL% neq 0 (
    echo Error: python ./flutter/tools/gn --unoptimized command failed
    exit /b %ERRORLEVEL%
)

rem Add Skia configuration to args.gn file
echo Adding Skia configuration to args.gn file...
echo skia_use_angle = true >> "out\host_debug_unopt\args.gn"
echo skia_use_egl = true >> "out\host_debug_unopt\args.gn"
echo Skia configuration added successfully to args.gn file

rem Execute second command: Build txt_lib
echo Executing: ninja -C out\host_debug_unopt flutter/third_party/txt:txt_lib
call ninja -C out\host_debug_unopt flutter/third_party/txt:txt_lib
if %ERRORLEVEL% neq 0 (
    echo Error: ninja -C out\host_debug_unopt flutter/third_party/txt:txt_lib command failed
    exit /b %ERRORLEVEL%
)

rem Execute third command: Build angle_lib
echo Executing: ninja -C out\host_debug_unopt third_party/angle:angle_lib
call ninja -C out\host_debug_unopt third_party/angle:angle_lib
if %ERRORLEVEL% neq 0 (
    echo Error: ninja -C out\host_debug_unopt third_party/angle:angle_lib command failed
    exit /b %ERRORLEVEL%
)

rem Execute fourth command: Build libEGL_static
echo Executing: ninja -C out\host_debug_unopt third_party/angle:libEGL_static
call ninja -C out\host_debug_unopt third_party/angle:libEGL_static
if %ERRORLEVEL% neq 0 (
    echo Error: ninja -C out\host_debug_unopt third_party/angle:libEGL_static command failed
    exit /b %ERRORLEVEL%
)

rem Return to original directory
echo Returning to original directory...
cd /d "%CURRENT_DIR%"

echo All commands executed successfully!
exit /b 0