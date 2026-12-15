@ECHO OFF

SETLOCAL ENABLEEXTENSIONS

IF NOT EXIST build MKDIR build

SET exe_name=soloquest.exe
SET compiler_flags=-strict-style -vet-tabs -collection:local=C:/Users/derri/Dev/odin/_LIBS
SET debug_build=-debug
SET release_build=-o:speed

IF "%1"=="clean" (
    CALL :clean
    EXIT /B %ERRORLEVEL%
) ELSE IF "%1"=="release" (
    SET build_mode=%release_build%
) ELSE (
    SET build_mode=%debug_build%
)

echo Build mode: %build_mode%
odin build src -out:build\%exe_name% %compiler_flags% %build_mode%

REM Force execution to quit at the end of the "main" logic
EXIT /B %ERRORLEVEL%

REM Function to delete files from build directory
:clean

DEL /S /Q build\*

EXIT /B 0
