@echo off
chcp 65001 >nul
title Сборка APK — Апокалипсис-Спасение AVtech

echo ========================================================
echo   СБОРКА ANDROID APK ДЛЯ AVTECH APOCALYPSE
echo ========================================================
echo.

if not exist "build" mkdir build

set "GODOT_EXE="

:: 1. Проверяем переменную окружения или стандартные пути установки Godot
where godot >nul 2>nul
if %errorlevel%==0 (
    set "GODOT_EXE=godot"
)

if "%GODOT_EXE%"=="" (
    for %%P in (
        "%USERPROFILE%\Desktop\Godot*.exe"
        "%USERPROFILE%\Downloads\Godot*.exe"
        "C:\Godot\Godot*.exe"
        "D:\Godot\Godot*.exe"
        "C:\Program Files\Godot\Godot*.exe"
    ) do (
        if exist "%%~P" (
            set "GODOT_EXE=%%~P"
            goto :found_godot
        )
    )
)

:found_godot
if "%GODOT_EXE%"=="" (
    echo [!] Не удалось автоматически найти Godot_v4.7*.exe
    set /p GODOT_EXE="Перетащи сюда файл Godot_v4.7.exe и нажми Enter: "
)

set GODOT_EXE=%GODOT_EXE:"=%

echo.
echo [*] Используется движок: "%GODOT_EXE%"
echo [*] Импорт ресурсов и сборка build\AVTech_Apocalypse.apk ...
echo.

"%GODOT_EXE%" --headless --import
"%GODOT_EXE%" --headless --export-debug "Android" "build/AVTech_Apocalypse.apk"

echo.
if exist "build\AVTech_Apocalypse.apk" (
    echo [OK] ГОТОВО! Файл создан: build\AVTech_Apocalypse.apk
    explorer /select,"build\AVTech_Apocalypse.apk"
) else (
    echo [ОШИБКА] APK не собрался. Проверь в Godot: Editor -^> Editor Settings -^> Export -^> Android (путь к Android SDK и Debug Keystore).
)
echo.
pause
