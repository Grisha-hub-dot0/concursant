@echo off
title Antivirus mini 1.0
color 0a
setlocal enabledelayedexpansion

echo ============================================
echo          ANTIVIRUS MINI 1.0
echo ============================================
echo.
echo [1] Сканировать систему
echo [2] Просмотреть карантин
echo [3] Выход
echo.
set /p choice="Выбери пункт (1-3): "

if "%choice%"=="1" goto scan
if "%choice%"=="2" goto quarantine
if "%choice%"=="3" exit
goto :eof

:scan
echo.
echo === СКАНИРОВАНИЕ ===
echo.
set found=0

rem -- 1. Проверка автозагрузки (реестр Run) --
echo [*] Проверка автозагрузки (реестр)...
for /f "tokens=1,2,*" %%a in ('reg query HKCU\Software\Microsoft\Windows\CurrentVersion\Run 2^>nul ^| findstr /i "REG_SZ"') do (
    echo     Найдено в автозагрузке: %%a = %%c
    set /a found+=1
)

rem -- 2. Проверка папки автозагрузки --
echo [*] Проверка папки автозагрузки...
for %%f in ("%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\*.*") do (
    echo     Файл в автозагрузке: %%~nxf
    set /a found+=1
)

rem -- 3. Поиск подозрительных файлов в Temp --
echo [*] Проверка папки Temp...
for %%f in ("%TEMP%\*.vbs" "%TEMP%\*.js" "%TEMP%\*.cmd") do (
    if exist "%%f" (
        echo     Подозрительный файл: %%f
        set /a found+=1
    )
)

rem -- 4. Поиск autorun.inf на дисках C: и D: --
echo [*] Проверка autorun.inf...
if exist "C:\autorun.inf" (
    echo     Подозрительный файл: C:\autorun.inf
    set /a found+=1
)
if exist "D:\autorun.inf" (
    echo     Подозрительный файл: D:\autorun.inf
    set /a found+=1
)

echo.
if %found%==0 (
    echo === РЕЗУЛЬТАТ: угроз не найдено. Система чиста! ===
) else (
    echo === РЕЗУЛЬТАТ: найдено подозрительных записей: %found% ===
    echo.
    set /p q="Отправить найденные файлы Temp в карантин? (y/n): "
    if /i "%q%"=="y" call :putinquarantine
)
echo.
pause
goto :eof

:putinquarantine
if not exist "%USERPROFILE%\Quarantine" md "%USERPROFILE%\Quarantine"
for %%f in ("%TEMP%\*.vbs" "%TEMP%\*.js" "%TEMP%\*.cmd") do (
    if exist "%%f" move /y "%%f" "%USERPROFILE%\Quarantine\" >nul && echo     В карантин: %%~nxf
)
echo Карантин: %USERPROFILE%\Quarantine
goto :eof

:quarantine
echo.
echo === КАРАНТИН ===
if exist "%USERPROFILE%\Quarantine" (
    dir /b "%USERPROFILE%\Quarantine" 2>nul
) else (
    echo Карантин пуст.
)
echo.
pause
goto :eof
