@echo off
setlocal
cd /d "%~dp0"
rem Boot Hill original Intel 8080 ROM build - zmac v1.3, no Python.
if defined ZMAC (
  set "ZMAC_BIN=%ZMAC%"
) else if exist "tools\zmac.exe" (
  set "ZMAC_BIN=tools\zmac.exe"
) else (
  set "ZMAC_BIN=zmac"
)
if not exist "src\boothill.asm" (echo ERROR: Missing source.& exit /b 1)
if not exist "roms\original\boothill.zip" (echo ERROR: Missing original ROM reference.& exit /b 1)
if not exist "build" mkdir build
if not exist "roms" mkdir roms
del /q "build\boothill.bin" "build\boothill.lst" "roms\boothill.zip" >nul 2>&1
echo [1/3] Assemble complete native source
"%ZMAC_BIN%" -c -o "build\boothill.bin" -x "build\boothill.lst" "src\boothill.asm"
if errorlevel 1 (echo ERROR: Assembly failed.& exit /b 1)
if not exist "build\boothill.bin" (echo ERROR: Missing output.& exit /b 1)
echo [2/3] Split and SHA-1 verify original 2 KB ROMs
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$ErrorActionPreference='Stop';" ^
 "$bytes=[IO.File]::ReadAllBytes('build\boothill.bin');if($bytes.Length -ne 8192){throw ('Expected 8192 bytes, got '+$bytes.Length)};" ^
 "$names=@('romh.cpu','romg.cpu','romf.cpu','rome.cpu');" ^
 "$hashes=@('e59a26c2f2fc67ab24301e22d2e3f33043acdf72','9f36c44b5ae5b912cdbbeb9ff11a42221b8362d2','b18e8ac9df40c4687ac1acd5174eb99f2ef60081','18c57b79df0c66052eef40a694779a5ade15d0e0');" ^
 "for($i=0;$i -lt 4;$i++){$part=[byte[]]::new(2048);[Array]::Copy($bytes,$i*2048,$part,0,2048);$file=Join-Path 'build' $names[$i];[IO.File]::WriteAllBytes($file,$part);$actual=(Get-FileHash $file -Algorithm SHA1).Hash.ToLowerInvariant();if($actual -ne $hashes[$i]){throw ($names[$i]+' SHA-1 mismatch: '+$actual)};Write-Host ($names[$i]+' OK '+$actual)}"
if errorlevel 1 (echo ERROR: ROM verification failed.& exit /b 1)
echo [3/3] Package MAME ROM set
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$ErrorActionPreference='Stop';Compress-Archive -LiteralPath @('build\romh.cpu','build\romg.cpu','build\romf.cpu','build\rome.cpu') -DestinationPath 'roms\boothill.zip' -Force"
if errorlevel 1 (echo ERROR: Packaging failed.& exit /b 1)
echo Build complete: roms\boothill.zip
exit /b 0
