@echo off
set TOOLVER="v2.3"
set REVISEDATE="2025/12/17"
REM ## collect Bot Agent information # Add disk utilization in GB format
Echo Starting up Collect BA info tool %TOOLVER%

REM Initialization of the script

set GETFS=0
set INSTDIR=0
set DEVNAME=%COMPUTERNAME%
setlocal EnableDelayedExpansion

REM Move to the directory where the batch file is located
cd %~dp0


REM ## Fetch the installation directory

REM Find the installation path for "For all users" installation 
reg.exe query "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Automation Anywhere Bot Agent\Parameters" /v "AppDirectory" >nul 2>nul || ( GOTO NOREG )
GOTO MAIN

:NOREG
REM Find the installation path for "Only for me" installation
reg.exe query "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "AutomationAnywhereBotAgent" >nul 2>nul || ( GOTO NOREG2 )
if "!INSTDIR!"=="0" (
FOR /F "skip=2 tokens=2,*" %%A IN ('reg.exe query "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "AutomationAnywhereBotAgent"') DO set "INSTDIR=%%B"
set INSTDIR=!INSTDIR:aastartupnm.bat=!
)
GOTO MAIN

:NOREG2
echo.
echo Could not detect Bot Agent installed. Script terminated.
echo.
exit /b

:MAIN

REM Reform the installation path
if "!INSTDIR!"=="0" (
FOR /F "skip=2 tokens=2,*" %%A IN ('reg.exe query "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Automation Anywhere Bot Agent\Parameters" /v "AppDirectory"') DO set "INSTDIR=%%B"
)

REM Capture the collected date regardless of Locale
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "Get-Date -Format yyyyMMdd"`) do set "OUTFILE=%%A"


REM Check if requested for any options
if "%1"=="/?" goto :showhelp
if "%1"=="/H" goto :showhelp
if "%1"=="/D" set GETFS=1
if "%1"=="/R" goto :remv

REM Prepare the folder to store all captured items
mkdir %OUTFILE%

REM ## Main routine to collect data

echo.
echo Now collecting required information , please hold on for a while.
echo.

REM Routine to collect full file system (If option /D was requested)
if "%GETFS%"=="1" (
echo Now collecting the entire file system structure of the device. 
echo Note : This will take several minutes depending on the size of the volume.
echo If the collection does not proceed for over 10 minutes , try hitting the Enter key once.
echo If nothing proceeds with that, once abort the run with Ctrl+C and try without the /D option.
dir /A /S /Q c:\ > %OUTFILE%\dir_c.log
echo.
echo Collected folder structure
)

REM Collecting system information
echo Collect BA info tool version is %TOOLVER% revised %REVISEDATE% >> %OUTFILE%\BA_info_vesion.log

REM Capture the time the collection has started
echo System time zone is >> %OUTFILE%\collect_start_end_time.log
tzutil /g >> %OUTFILE%\collect_start_end_time.log
echo. >> %OUTFILE%\collect_start_end_time.log
echo Start data collection time is >> %OUTFILE%\collect_start_end_time.log
echo %date:~10,4%-%date:~4,2%-%date:~7,2% %time:~0,2%:%time:~3,2%:%TIME:~6,2% >> %OUTFILE%\collect_start_end_time.log
echo %date% >> %OUTFILE%\collect_start_end_time.log

REM Capture username
whoami > %OUTFILE%\whoami.log
REM Capture system information
systeminfo > %OUTFILE%\systeminfo.log
REM Capture system information(msinfo32)
msinfo32.exe /nfo %OUTFILE%\%Computername%-msinfo.nfo
REM [Removed logic] wmic cpu get name > %OUTFILE%\cpuname.log
REM Capture Processor information
echo NAME > %OUTFILE%\cpuname.log
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -ExpandProperty Name" >> %OUTFILE%\cpuname.log
REM [Removed logic] wmic cpu get NumberOfCores >> %OUTFILE%\cpuname.log
echo NumberOfCores >> %OUTFILE%\cpuname.log
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -ExpandProperty NumberOfCores" >> %OUTFILE%\cpuname.log
REM [Removed logic] wmic cpu get NumberOfEnabledCore >> %OUTFILE%\cpuname.log
echo NumberOfEnabledCore >> %OUTFILE%\cpuname.log
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -ExpandProperty NumberOfEnabledCore" >> %OUTFILE%\cpuname.log
REM [Removed logic] wmic cpu get NumberOfLogicalProcessors  >> %OUTFILE%\cpuname.log
echo NumberOfLogicalProcessors >> %OUTFILE%\cpuname.log
powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -ExpandProperty NumberOfLogicalProcessors"  >> %OUTFILE%\cpuname.log
REM Capture disk usage information
REM [Removed logic] wmic logicaldisk list brief > %OUTFILE%\wmic_disk.log
powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID, VolumeName, FileSystem, Size, FreeSpace" > %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
echo C: >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='C:'\").Size / 1GB -as [int]).ToString() 'GB total'" >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='C:'\").FreeSpace / 1GB -as [int]).ToString() 'GB free'" >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
echo D: >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='D:'\").Size / 1GB -as [int]).ToString() 'GB total'" >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='D:'\").FreeSpace / 1GB -as [int]).ToString() 'GB free'" >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
echo E: >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='E:'\").Size / 1GB -as [int]).ToString() 'GB total'" >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='E:'\").FreeSpace / 1GB -as [int]).ToString() 'GB free'" >> %OUTFILE%\disk_usage.log
REM Capture environment variables information
set > %OUTFILE%\env_vars.log
REM Capture browser version information
reg query "HKEY_CURRENT_USER\Software\Microsoft\Edge\BLBeacon" /v version > %OUTFILE%\edge_version.log 2>&1
reg query "HKEY_CURRENT_USER\Software\Google\Chrome\BLBeacon" /v version > %OUTFILE%\chrome_version.log 2>&1
REM Capture the Bot Agent version
REM [Removed logic] wmic product where "name='Automation Anywhere Bot Agent'" get version > %OUTFILE%\BA_version.log
powershell -NoProfile -Command "Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*,HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object { $_.DisplayName -eq 'Automation Anywhere Bot Agent' } > %OUTFILE%\BA_version.log
echo Collected system information

REM Capture process information
tasklist > %OUTFILE%\tasklist.log
tasklist /svc > %OUTFILE%\tasklist_svc.log
REM Updated after v.29 release
tasklist -v | findstr "java nssm NodeManager BotLauncher TriggerListener ChildSessionLauncher" > %OUTFILE%\svc_acct.log
tasklist /fi "memusage gt 100000" > %OUTFILE%\tasklist_high.log
echo Collected process information

REM Capture network information
ipconfig /all > %OUTFILE%\ipconfig.log
netstat -r  > %OUTFILE%\netstat_r.log
REM [Removed logic] wmic process get processid,parentprocessid,executablepath > %OUTFILE%\wmic_process.log
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Select-Object ProcessId, ParentProcessId, ExecutablePath | Format-Table -AutoSize"  > %OUTFILE%\parent_process.log
netstat -nao > %OUTFILE%\netstat.log
netstat -nao | findstr "ESTAB" > %OUTFILE%\netstat_EST.log
netstat -nao | findstr "LISTEN" > %OUTFILE%\netstat_LSN.log
netsh winhttp show proxy > %OUTFILE%\proxy_info.log

echo Now collecting network information

REM Prepare to check nslookup of customer URL 
if exist "%userprofile%\AppData\Local\AutomationAnywhere\registration.properties" (

REM ## Start of Logic for "Only for me" installation

mkdir %OUTFILE%\registUsr
copy "%userprofile%\AppData\Local\AutomationAnywhere\registration.properties" %OUTFILE%\registUsr >NUL
for /f "usebackq delims=" %%A in (`type %OUTFILE%\registUsr\registration.properties ^| findstr crURL`) do set CRURL=%%A
REM Add logic to remove port number if the CR use ports other than 80 or 443  20241018
set CRURL=!CRURL:*//=!
set TRIMST=!CRURL:*^\=!
set TRIMST=^\!TRIMST!
call set CRURL=%%CRURL:!TRIMST!=%%
set CRURL=!CRURL:^\=!
set CRURL=!CRURL:^:=!

REM Capture nslookup and reachability of customer URL
nslookup !CRURL! > %OUTFILE%\nslookup_usr.log 2> NUL
ping -4 -n 10 !CRURL! > %OUTFILE%\ping_crurl.log 2> NUL
tracert -h 10 -w 50 !CRURL! > %OUTFILE%\trace_crurl.log 2> NUL

REM exit /b

REM Capture network reachabilty 
ping -4 -n 2 8.8.8.8 >> %OUTFILE%\ping_urls.log 2> NUL
echo --Ping done.
echo --Trace still going on - 1/3
tracert -h 10 -w 50 aai-artifacts.my.automationanywhere.digital >> %OUTFILE%\tracert_urls.log 2> NUL
echo --Trace still going on - 2/3
tracert -h 10 -w 50 license.automationanywhere.digital >> %OUTFILE%\tracert_urls.log 2> NUL
echo --Trace done - 3/3

REM Capture the AADiagnosticUtility results
for /f "usebackq delims=" %%A in (`type %OUTFILE%\registUsr\registration.properties ^| findstr crURL`) do set CRURLP=%%A
set CRURLP=!CRURLP:\=!
set CRURLP=!CRURLP:*http=http!
echo %date% %time% > %OUTFILE%\aadiag_list_usr.log
"%userprofile%\AppData\Local\Programs\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -list >> %OUTFILE%\aadiag_list_usr.log
echo %date% %time% > %OUTFILE%\aadiag_ping_usr.log
"%userprofile%\AppData\Local\Programs\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -ping !CRURLP! >> %OUTFILE%\aadiag_ping_usr.log
echo %date% %time% > %OUTFILE%\aadiag_ws_error_usr.log
"%userprofile%\AppData\Local\Programs\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -checkWSError !CRURLP! >> %OUTFILE%\aadiag_ws_error_usr.log
echo %date% %time% > %OUTFILE%\aadiag_dl_error_usr.log
"%userprofile%\AppData\Local\Programs\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -checkDownloadError !CRURLP! >> %OUTFILE%\aadiag_dl_error_usr.log
echo %date% %time% > %OUTFILE%\aadiag_chk_proxy.log
"%userprofile%\AppData\Local\Programs\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -checkProxy !CRURLP! >> %OUTFILE%\aadiag_chk_proxy.log
move aaDiagnosticUtility_log.txt %OUTFILE% > NUL

REM ## End of Logic for "Only for me" installation

)


REM Prepare to check nslookup of customer URL 
if exist C:\Windows\System32\config\systemprofile\AppData\Local\AutomationAnywhere\registration.properties (

REM ## Start of Logic for "For all users" installation

mkdir %OUTFILE%\registSys
copy C:\Windows\System32\config\systemprofile\AppData\Local\AutomationAnywhere\registration.properties %OUTFILE%\registSys >NUL

for /f "usebackq delims=" %%A in (`type %OUTFILE%\registSys\registration.properties ^| findstr crURL`) do set CRURL=%%A

REM Add logic to remove port number if the CR use ports other than 80 or 443 ; 20241018
set CRURL=!CRURL:*//=!
set TRIMST=!CRURL:*^\=!
set TRIMST=^\!TRIMST!
call set CRURL=%%CRURL:!TRIMST!=%%
set CRURL=!CRURL:^\=!
set CRURL=!CRURL:^:=!

REM Capture nslookup and reachability of customer URL
nslookup !CRURL! > %OUTFILE%\nslookup_sys.log 2> NUL
ping -4 -n 10 !CRURL! > %OUTFILE%\ping_crurl.log 2> NUL
tracert -h 10 -w 50 !CRURL! > %OUTFILE%\trace_crurl.log 2> NUL

REM Capture network reachabilty 
ping -4 -n 2 8.8.8.8 >> %OUTFILE%\ping_urls.log 2> NUL
echo --Ping done.
echo --Trace still going on - 1/3
tracert -h 10 -w 50 aai-artifacts.my.automationanywhere.digital >> %OUTFILE%\tracert_urls.log 2> NUL
echo --Trace still going on - 2/3
tracert -h 10 -w 50 license.automationanywhere.digital >> %OUTFILE%\tracert_urls.log 2> NUL
echo --Trace done - 3/3

REM Capture the AADiagnosticUtility results
for /f "usebackq delims=" %%A in (`type %OUTFILE%\registSys\registration.properties ^| findstr crURL`) do set CRURLP=%%A
set CRURLP=!CRURLP:\=!
set CRURLP=!CRURLP:*http=http!
echo %date% %time% > %OUTFILE%\aadiag_list.log
"C:\Program Files\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -list >> %OUTFILE%\aadiag_list.log
echo %date% %time% > %OUTFILE%\aadiag_ping.log
"C:\Program Files\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -ping !CRURLP! >> %OUTFILE%\aadiag_ping.log
echo %date% %time% > %OUTFILE%\aadiag_ws_error.log
"C:\Program Files\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -checkWSError !CRURLP! >> %OUTFILE%\aadiag_ws_error.log
echo %date% %time% > %OUTFILE%\aadiag_dl_error.log
"C:\Program Files\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -checkDownloadError !CRURLP! >> %OUTFILE%\aadiag_dl_error.log
echo %date% %time% > %OUTFILE%\aadiag_chk_proxy.log
"C:\Program Files\Automation Anywhere\Bot Agent\AADiagnosticUtility.exe" -checkProxy !CRURLP! >> %OUTFILE%\aadiag_chk_proxy.log
move aaDiagnosticUtility_log.txt %OUTFILE% > NUL

REM ## End of Logic for "For all users" installation

)

echo Collected network information

REM Collect recent logs (For "For all users" installation
if exist C:\ProgramData\AutomationAnywhere\BotRunner\Logs\Node_Manager.log (
	mkdir %OUTFILE%\Logs
	copy C:\ProgramData\AutomationAnywhere\BotRunner\Logs\*.log %OUTFILE%\Logs >NUL
	dir /A /S C:\ProgramData\AutomationAnywhere\BotRunner\Logs > %OUTFILE%\log_dir.log

	echo Collected recent logs
)

REM Collect recent logs (For "Only for me" installation
if exist "%userprofile%\AppData\Local\AutomationAnywhere\BotRunner\Logs\Node_Manager.log" (
	mkdir %OUTFILE%\Logs_usr
	copy %userprofile%\AppData\Local\AutomationAnywhere\BotRunner\Logs\*.log  %OUTFILE%\Logs_usr >NUL
	dir /A /S "%userprofile%\AppData\Local\AutomationAnywhere\BotRunner\Logs" > %OUTFILE%\log_dir.log >NUL
	echo Collected recent logs
)

REM Capture Bot Agent settings configuration files
if "!INSTDIR!" NEQ "0" (
	mkdir %OUTFILE%\config
	set INSTDIR=!INSTDIR:"=!
	copy "!INSTDIR!config\*.xml"  %OUTFILE%\config >NUL
	copy "!INSTDIR!\config\*.xml"  %OUTFILE%\config >NUL
	copy "!INSTDIR!config\*.properties"  %OUTFILE%\config >NUL
	copy "!INSTDIR!\config\*.properties"  %OUTFILE%\config >NUL
)

REM Capture System/Application/Security logs ; Added 20230802
"C:\Windows\System32\wevtutil.exe" epl Application %OUTFILE%\%Computername%_Application_log.evtx
"C:\Windows\System32\wevtutil.exe" epl System %OUTFILE%\%Computername%_System_log.evtx
"C:\Windows\System32\wevtutil.exe" epl Security %OUTFILE%\%Computername%_Security_log.evtx

REM Capture Terminal access logs 2024/06/15
if exist "%SystemRoot%\System32\winevt\Logs\Microsoft-Windows-TerminalServices-LocalSessionManager*.evtx" (
copy %SystemRoot%\System32\winevt\Logs\Microsoft-Windows-TerminalServices-LocalSessionManager*.evtx  %OUTFILE% >NUL
)

REM Get timestamp of data collection completion
echo Completed data collection time (before compression) is >> %OUTFILE%\collect_start_end_time.log
echo %date:~10,4%-%date:~4,2%-%date:~7,2% %time:~0,2%:%time:~3,2%:%TIME:~6,2% >> %OUTFILE%\collect_start_end_time.log
echo %date% >> %OUTFILE%\collect_start_end_time.log

REM Archive collected information
echo.
echo Now generating archive
powershell compress-archive %OUTFILE% %OUTFILE%_%DEVNAME%_BA.zip
echo Done

echo.
echo Completed collecting all required information. 
echo.
echo Please share the generated %OUTFILE%_%DEVNAME%_BA.zip file to Automation Anywhere support.
echo.
echo ## If you see any error messages during the exection of the script , please share the screenshot as well.
echo.
PAUSE
echo End of script.
echo.

exit /b


:showhelp

echo.
echo Collect information from the host with Bot Agent for Automation360 software is installed.
echo By running from the command prompt, it will generate a ZIP file containing the collected information.
echo Please send the generated ZIP file to Automation Anywhere support team representative. 
echo.
echo collect_ba_info.bat [/R][/D]
echo.
echo Parameters:
echo   /R		Removes information and archived file collected on that date. Will not harm the original files.
echo   /D		Includes full folder structure of the device. This may take several additional minutes.
echo.
exit /b

:remv

echo.
echo Deleting information collected today.
echo.
rmdir /S %OUTFILE%
del %OUTFILE%* 

exit /b

