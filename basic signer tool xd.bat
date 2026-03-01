@echo off
title EXE Signer & Info Tool
color 0A
setlocal enabledelayedexpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Please right-click and "Run as Administrator"
    pause & exit /b
)

set "st_path="
for /r "C:\Program Files (x86)\Windows Kits" %%i in (signtool.exe) do (
    if exist "%%i" set "st_path=%%i"
)

if "!st_path!"=="" (
    echo SignTool.exe not found. 
    echo Please install the Windows SDK.
    pause & exit /b
)

:START_MENU
cls
echo ==================================================
echo             EXE SIGNER & INFO TOOL
echo ==================================================
echo [1] Sign an EXE
echo [2] View Signature/Cert Information
echo [3] Exit
echo ==================================================
set /p user_opt="Selection: "

if "%user_opt%"=="1" goto DO_SIGN
if "%user_opt%"=="2" goto DO_CHECK
if "%user_opt%"=="3" exit
goto START_MENU

:DO_SIGN
cls
set /p "target_file=Drag and drop the EXE to sign: "
set "target_file=%target_file:"=%"

if not exist "%target_file%" (
    echo File not found.
    pause & goto START_MENU
)

echo.
set /p "name_of_cert=Enter a name for your certificate: "
if "%name_of_cert%"=="" set "name_of_cert=MyNewCert"

set "pfx_out=%~dp0%name_of_cert%.pfx"

echo [INFO] Creating certificate
(
echo [req]
echo distinguished_name = req_distinguished_name
echo prompt = no
echo [req_distinguished_name]
echo CN = %name_of_cert%
)>"%temp%\cert_config.txt"

openssl req -x509 -newkey rsa:2048 -keyout "%temp%\tempkey.pem" -out "%temp%\tempcert.pem" -days 365 -nodes -config "%temp%\cert_config.txt" 2>nul
openssl pkcs12 -export -out "%pfx_out%" -inkey "%temp%\tempkey.pem" -in "%temp%\tempcert.pem" -passout pass:1 2>nul

del "%temp%\cert_config.txt" "%temp%\tempkey.pem" "%temp%\tempcert.pem" >nul 2>&1

echo [INFO] Signing file
"!st_path!" sign /f "%pfx_out%" /p 1 /fd SHA256 /t http://timestamp.digicert.com "%target_file%"

if %errorlevel% equ 0 (
    echo.
    echo File signed with %name_of_cert%.pfx
) else (
    echo.
    echo Signing failed. Make sure OpenSSL is installed and in your PATH.
)
pause
goto START_MENU

:DO_CHECK
cls
set /p "check_file=Drag and drop EXE to check: "
set "check_file=%check_file:"=%"

echo.
echo --- Signature & Certificate Details ---
st_path!" verify /pa /v "%check_file%"
echo ---------------------------------------
pause
goto START_MENU