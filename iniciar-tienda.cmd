@echo off
chcp 65001 >nul
setlocal
title Sexta Shoes - Tienda online
cd /d "%~dp0"

rem Usar el Node.js portable instalado en la carpeta del usuario, si existe.
set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"

where node >nul 2>nul
if errorlevel 1 (
  echo.
  echo No se encontro Node.js. Instalalo desde https://nodejs.org ^(version 24 o superior^).
  echo.
  pause
  exit /b 1
)

if not exist "node_modules\next\package.json" (
  echo Instalando dependencias por primera vez...
  call npm install
  if errorlevel 1 goto error
)

if not exist ".next\BUILD_ID" (
  echo Preparando la tienda por primera vez...
  call npm run build
  if errorlevel 1 goto error
)

echo.
echo ============================================================
echo   SEXTA SHOES - Tienda online
echo ============================================================
echo   Tienda:  http://localhost:3000
echo   Panel:   http://localhost:3000/admin
echo   Deja esta ventana abierta mientras uses la tienda.
echo   Para apagarla: cerra la ventana o presiona Ctrl+C.
echo ============================================================
echo.

if /i not "%~1"=="--no-open" (
  start "" /b powershell -NoProfile -WindowStyle Hidden -Command "Start-Sleep -Seconds 3; Start-Process 'http://localhost:3000'"
)

call npm run start
goto end

:error
echo.
echo No se pudo preparar la tienda. Revisa los mensajes de arriba.
echo.
pause
exit /b 1

:end
endlocal
