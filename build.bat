@echo off
setlocal
cd /d "%~dp0"
rem Treasure Cove original Z80 cartridge build - zmac 1.3, no Python.
if not defined ZMAC set "ZMAC=%CD%\tools\zmac.exe"
if not exist "src\treasure.asm" exit /b 1
if not exist "src\HVGLIB.H" exit /b 1
if not exist "roms\original\treasure.zip" exit /b 1
if not exist build mkdir build
del /q "build\treasure.bin" "build\treasure.lst" "roms\treasure.zip" >nul 2>&1
echo [1/3] Assemble complete Z80 source
pushd src
"%ZMAC%" -o ..\build\treasure.bin -x ..\build\treasure.lst treasure.asm
set "ASSEMBLY_RESULT=%ERRORLEVEL%"
popd
if not "%ASSEMBLY_RESULT%"=="0" exit /b 1
echo [2/3] Verify original cartridge
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Add-Type -AssemblyName System.IO.Compression.FileSystem; $p='build\treasure.bin'; if((Get-Item $p).Length -ne 8192){throw 'Wrong ROM size'}; if((Get-FileHash $p -Algorithm SHA1).Hash -ne '3c2a01b0b73664be5b332db2a0d7a91bdee2fdab'){throw 'SHA-1 mismatch'}; $z=[IO.Compression.ZipFile]::OpenRead((Resolve-Path 'roms\original\treasure.zip').Path); try{$e=$z.GetEntry('treasure.bin'); if(!$e){throw 'Missing reference member'}; $s=$e.Open(); try{$m=New-Object IO.MemoryStream; $s.CopyTo($m); if([Convert]::ToBase64String($m.ToArray()) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path $p).Path))){throw 'Byte comparison failed'}}finally{$s.Dispose()}}finally{$z.Dispose()}; Write-Host 'treasure.bin OK'"
if errorlevel 1 exit /b 1
echo [3/3] Package MAME cartridge
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Compress-Archive -LiteralPath 'build\treasure.bin' -DestinationPath 'roms\treasure.zip' -Force"
if errorlevel 1 exit /b 1
echo Build complete: roms\treasure.zip
exit /b 0
