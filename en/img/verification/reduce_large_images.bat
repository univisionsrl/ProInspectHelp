@echo off
setlocal enabledelayedexpansion

REM Script per ridurre immagini PNG maggiori di 100KB e convertire tutte in JPEG
REM Uso: reduce_large_images.bat

echo ========================================
echo Script riduzione immagini PNG e conversione JPEG
echo ========================================

REM Verifica se ImageMagick è nel PATH
where convert >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    where magick >nul 2>nul
    if %ERRORLEVEL% NEQ 0 (
        echo ERRORE: ImageMagick non trovato nel PATH!
        echo.
        echo Prova a:
        echo 1. Aggiungere ImageMagick al PATH di sistema
        echo 2. O specifica il percorso completo es: "C:\Program Files\ImageMagick-7.1.0-Q16\magick.exe"
        pause
        exit /b 1
    ) else (
        set CONVERT_CMD=magick convert
        echo Trovato: magick
    )
) else (
    set CONVERT_CMD=convert
    echo Trovato: convert
)

echo.
echo ATTENZIONE: Assicurati di aver fatto checkout su TFS delle immagini!
echo Premi un tasto per continuare o chiudi per annullare...
pause >nul

echo.
echo FASE 1: Ridimensionamento immagini PNG maggiori di 100KB
echo ----------------------------------------

set /a resized=0
set /a total_saved=0

REM Trova e ridimensiona PNG > 100KB
for /r %%F in (*.png) do (
    set "file=%%F"
    set "size=%%~zF"
    
    REM Controlla se maggiore di 100KB (102400 bytes)
    if !size! GTR 102400 (
        echo Elaborando: %%~nxF [!size! bytes]
        
        REM Ridimensiona al 75%
        %CONVERT_CMD% "%%F" -resize 75%% "%%F.tmp" 2>nul
        
        if exist "%%F.tmp" (
            REM Controlla nuova dimensione
            for %%T in ("%%F.tmp") do set "newsize=%%~zT"
            
            if !newsize! LSS !size! (
                move /y "%%F.tmp" "%%F" >nul
                set /a saved=!size!-!newsize!
                set /a resized+=1
                set /a total_saved+=!saved!
                echo   OK: Ridotta da !size! a !newsize! bytes
            ) else (
                del "%%F.tmp" 2>nul
                echo   - Nessun miglioramento
            )
        )
    )
)

echo.
echo FASE 2: Conversione tutte le PNG in JPEG  
echo ----------------------------------------

set /a converted=0

REM Converti tutte le PNG in JPEG
for /r %%F in (*.png) do (
    set "pngfile=%%F"
    set "jpgfile=%%~dpnF.jpg"
    set "size=%%~zF"
    
    echo Convertendo: %%~nxF
    
    REM Converti in JPEG con qualita 85
    !CONVERT_CMD! "%%F" -quality 85 "!jpgfile!" 2>nul
    
    if exist "!jpgfile!" (
        REM Ottieni dimensione JPEG
        for %%J in ("!jpgfile!") do set "jpgsize=%%~zJ"
        
        set /a saved=!size!-!jpgsize!
        set /a converted+=1
        set /a total_saved+=!saved!
        
        echo   OK: PNG [!size! bytes] -^> JPEG [!jpgsize! bytes]
        
        REM Elimina PNG originale
        del "%%F" 2>nul
    ) else (
        echo   ERRORE: Conversione fallita
    )
)

echo.
echo ========================================
echo Elaborazione completata!
echo Immagini ridimensionate: %resized%
echo Immagini convertite PNG-^>JPEG: %converted%
echo.
echo ATTENZIONE: Ora dovrai aggiornare i riferimenti 
echo alle immagini nei file .md da .png a .jpg
echo ========================================

pause