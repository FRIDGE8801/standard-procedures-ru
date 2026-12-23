@echo off
setlocal
cd /d "%~dp0"
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (echo .NET Framework compiler not found. & exit /b 1)
if not exist build mkdir build
"%CSC%" /nologo /target:winexe /optimize+ /out:build\StandardProceduresRU-Setup.exe /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Web.Extensions.dll /resource:payload\standard_procedures_ru.po,payload.standard_procedures_ru.po /resource:payload\language_selector.gd,payload.language_selector.gd /resource:payload\ZelTerminalMono-Regular.ttf,payload.ZelTerminalMono-Regular.ttf /resource:payload\ZelTerminalMono-OFL.txt,payload.ZelTerminalMono-OFL.txt /resource:payload\ZelTerminalMono-README.txt,payload.ZelTerminalMono-README.txt installer\Program.cs
exit /b %errorlevel%
