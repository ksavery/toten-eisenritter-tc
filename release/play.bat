@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0..\run"
set "ENGINE=%UZDOOM%"
if "%ENGINE%"=="" set "ENGINE=uzdoom.exe"
set "FILES=TotenEisenritter.pk3"
if exist "TotenEisenritter-data.pk3" set "FILES=!FILES! TotenEisenritter-data.pk3"
for %%F in (VSWAP.* GAMEMAPS.* MAPTEMP.* MAPHEAD.*) do (
    if exist "%%F" set "FILES=!FILES! %%F"
)
"%ENGINE%" -iwad Wolf3D-TC.ipk3 -file !FILES! %*
