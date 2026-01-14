@echo off
set TOOLVER="v2.3"
set REVISEDATE="2025/12/17"
REM ## Collect Control Room information # Add disk utilization in GB format
Echo Starting up Collect CR info tool %TOOLVER%

REM Initialization of the script

set GETFS=0
set INSTDIR=0
set DEVNAME=%COMPUTERNAME%
setlocal EnableDelayedExpansion

REM Move to the directory where the batch file is located
cd %~dp0

rem Capture the collected date regardless of Locale
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "Get-Date -Format yyyyMMdd"`) do set "OUTFILE=%%A"

REM Check if requested for any options
if "%1"=="/?" goto :showhelp
if "%1"=="/H" goto :showhelp
if "%1"=="/R" goto :remv
if "%1"=="/I" set INSTDIR=%~s2
if "%1"=="/D" set GETFS=1

REM Fetch the installation directory

if "%INSTDIR%"=="0" (
FOR /F "skip=2 tokens=2,*" %%A IN ('reg.exe query "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Automation Anywhere Control Room Bot Compiler Service\Parameters" /v "AppDirectory"') DO set "INSTDIR=%%B"
)

if "%INSTDIR%"=="0" (
echo Unable to find installation directory of Automation360. Aborting data collection.
echo Please try using the /I option to specify the installation directory.
exit /b
)

REM ## Main routine to collect data

echo Detected installation at %INSTDIR%
echo.
echo Now collecting required information , please hold on for a while.
echo.

mkdir %OUTFILE%

REM Routine to collect full file system (If option /D was requested)
if "%GETFS%"=="1" (
REM dir c:\
echo.
echo Now collecting the entire file system structure of the device. 
echo Note : This will take several minutes depending on the size of the volume.
echo If the collection does not proceed for over 10 minutes , try hitting the Enter key once.
echo If nothing proceeds with that, once abort the run with Ctrl+C and try without the /D option.
dir /A /S /Q c:\ > %OUTFILE%\dir_c.log
echo Collected folder structure
)


REM ## Collecting system information
echo Collect CR info tool version is %TOOLVER% revised %REVISEDATE% >> %OUTFILE%\CR_info_vesion.log
REM Capture the time the collection has started
echo System time zone is >> %OUTFILE%\collect_start_end_time.log
tzutil /g >> %OUTFILE%\collect_start_end_time.log
echo. >> %OUTFILE%\collect_start_end_time.log
echo Start data collection time is >> %OUTFILE%\collect_start_end_time.log
echo %date:~10,4%-%date:~4,2%-%date:~7,2%%time:~0,2%:%time:~3,2%:%TIME:~6,2% >> %OUTFILE%\collect_start_end_time.log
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
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='C:'\").Size / 1GB -as [int]).ToString() 'GB total, '" >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='C:'\").FreeSpace / 1GB -as [int]).ToString() 'GB free'" >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
echo D: >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='D:'\").Size / 1GB -as [int]).ToString() 'GB total, '" >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='D:'\").FreeSpace / 1GB -as [int]).ToString() 'GB free'" >> %OUTFILE%\disk_usage.log
echo. >> %OUTFILE%\disk_usage.log
echo E: >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='E:'\").Size / 1GB -as [int]).ToString() 'GB total, '" >> %OUTFILE%\disk_usage.log
powershell -command "Write-Host ((Get-WmiObject Win32_LogicalDisk -Filter \"DeviceID='E:'\").FreeSpace / 1GB -as [int]).ToString() 'GB free'" >> %OUTFILE%\disk_usage.log

REM Capture environment variables information
set > %OUTFILE%\env_vars.log
echo Collected system information

REM Capture process information
tasklist > %OUTFILE%\tasklist.log
tasklist /svc > %OUTFILE%\tasklist_svc.log
tasklist -v | findstr "java nssm" > %OUTFILE%\svc_acct.log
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


REM Added get_AA_listen_ports script , 2023/04/07
REM Capture LISTEN ports information
powershell -file ".\get_AA_listen_ports_to_file.ps1"

echo Collected network information

REM Collecting installation/config files
mkdir %OUTFILE%\install
copy "%INSTDIR%\aae-installsummary.html" %OUTFILE%\install >NUL
mkdir %OUTFILE%\config
copy "%INSTDIR%\config\*.properties" %OUTFILE%\config >NUL
copy "%INSTDIR%\config\*.xml" %OUTFILE%\config >NUL
mkdir %OUTFILE%\config\dynamic
copy "%INSTDIR%\config\dynamic\ignite_node_id.txt" %OUTFILE%\config\dynamic >NUL
mkdir %OUTFILE%\elasticsearch
copy "%INSTDIR%\elasticsearch\config\elasticsearch.yml" %OUTFILE%\elasticsearch >NUL
mkdir %OUTFILE%\opensearch
copy "%INSTDIR%\elasticsearch\config\opensearch.yml" %OUTFILE%\opensearch >NUL
mkdir %OUTFILE%\traefik
copy "%INSTDIR%\traefik\traefik.toml" %OUTFILE%\traefik >NUL
copy "%INSTDIR%\traefik\config\dynamic\*.toml" %OUTFILE%\traefik >NUL

move LISTEN_ports.txt %OUTFILE%\LISTEN_ports.txt >NUL

echo Collected installation/config information

REM Collect recent logs , even if using custom log directory , 2023/7/27
REM Corrected the \config path for log4j2.xml file , 2023/11/22
set LOG4JLOC="%INSTDIR%\config\log4j2.xml"
findstr /r "Property.name=.logPath." %LOG4JLOC% > log_folder.tmp
set LOGP=
set /p LOGP= < log_folder.tmp 
if exist log_folder.tmp ( del log_folder.tmp )
set LOGP="%LOGP%"
rem Trimming the trailing 12 chars
set LOGP=%LOGP:~0,-12%
rem Trimming the leading 34 chars
set LOGP=%LOGP:~34%
dir /A /S "%LOGP%" > %OUTFILE%\log_dir.log

REM Collect *.log files
if exist %LOGP%\WebCR.log (
	mkdir %OUTFILE%\Logs
	copy "%LOGP%\*.log" %OUTFILE%\Logs >NUL
	echo Collected recent logs
)


REM Collect A360Monitoring Logs : Added 20240411

if exist C:\ProgramData\AutomationAnywhere\Logs\A360Monitoring (
	mkdir %OUTFILE%\A360Monitoring
	robocopy /NDL /NP /NJH /NJS /NFL /NC /MAXAGE:31 /S c:\ProgramData\AutomationAnywhere\Logs\A360Monitoring\ %OUTFILE%\A360Monitoring >NUL
	echo Collected recent A360Monitoring logs
)

REM Collect A360Monitoring Logs (If the ProgramData is on D: drive) : Added 20250604

if exist D:\ProgramData\AutomationAnywhere\Logs\A360Monitoring (
	mkdir %OUTFILE%\A360Monitoring
	robocopy /NDL /NP /NJH /NJS /NFL /NC /MAXAGE:31 /S D:\ProgramData\AutomationAnywhere\Logs\A360Monitoring\ %OUTFILE%\A360Monitoring >NUL
	echo Collected recent A360Monitoring logs(From D:)
)

REM Collect System/Application/Security logs ; Added 20230802

"C:\Windows\System32\wevtutil.exe" epl Application %OUTFILE%\%Computername%_Application_log.evtx
"C:\Windows\System32\wevtutil.exe" epl System %OUTFILE%\%Computername%_System_log.evtx
"C:\Windows\System32\wevtutil.exe" epl Security %OUTFILE%\%Computername%_Security_log.evtx

REM Get timestamp of data collection completion
echo Completed data collection time (before compression) is >> %OUTFILE%\collect_start_end_time.log
echo %date:~10,4%-%date:~4,2%-%date:~7,2%%time:~0,2%:%time:~3,2%:%TIME:~6,2% >> %OUTFILE%\collect_start_end_time.log
echo %date% >> %OUTFILE%\collect_start_end_time.log


REM Archive collected information

echo.
echo Now generating archive
powershell compress-archive %OUTFILE% %OUTFILE%_%DEVNAME%_CR.zip
echo Done

echo.
echo Completed collecting all required information. 
echo.
echo Please share the generated %OUTFILE%_%DEVNAME%_CR.zip file to Automation Anywhere support.
echo.
echo ## If you see any error messages during the exection of the script , please share the screenshot as well.
echo.
PAUSE
echo End of script.
echo.



exit /b


:showhelp

echo.
echo Collect information from the host with the Automation360 software installed.
echo By running from the command prompt, it will generate a ZIP file containing the collected information.
echo Please send the generated ZIP file to Automation Anywhere support team representative. 
echo.
echo collect_cr_info.bat [/I Directory][/R][/D]
echo.
echo Parameters:
echo   /I Directory	Forcibly specify the installation directory of Automation360. 
echo	( Example : collect_CR_info.bat /I "C:\Program/ Files\Automation/ Anywhere\Automation360" )
echo   /R		Removes information and archived file collected on that date. Will not harm the original files.
echo   /D		Includes full folder structure of the device. This may take several minutes.
echo.
exit /b

:remv

echo.
echo Deleting information collected today.
echo.
rmdir /S %OUTFILE%
del %OUTFILE%* 

exit /b

