@echo off
chcp 65001 >nul
title Arayüz denemesi
cd /d "%~dp0"
echo.
echo   Arayüz denemesi açılıyor. Önce küçük bir sunucu, sonra oyun başlayacak.
echo.
echo   F3          yer listesi
echo   Page Down   sonraki yer
echo   Page Up     önceki yer
echo.
start "Arayüz deneme sunucusu" /min "%~dp0MTA Server.exe" --config arayuz.conf
timeout /t 7 /nobreak >nul
set "MTA=%ProgramFiles(x86)%\MTA San Andreas 1.6\Multi Theft Auto.exe"
if exist "%MTA%" goto dogrudan
start "" mtasa://127.0.0.1:22013
goto son
:dogrudan
start "" "%MTA%" mtasa://127.0.0.1:22013
:son
echo   İşin bitince "Arayüz deneme sunucusu" penceresini kapatabilirsin.
timeout /t 12 >nul
