
@echo off
setlocal

if "%~1"=="" (
    echo Usage: transpile.bat ^<JavaSource.java^>
    exit /b 1
)

java -jar "%~dp0target\java-antlr4-to-c99-1.0.0.jar" "%~1"

endlocal
