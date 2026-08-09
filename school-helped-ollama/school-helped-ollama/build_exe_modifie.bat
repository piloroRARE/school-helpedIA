@echo off
setlocal EnableExtensions EnableDelayedExpansion

echo ============================================================
echo   School Helper - Construction de l'executable Windows
echo ============================================================
echo.

REM Verifie que Python est installe et accessible
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERREUR] Python n'est pas trouve dans le PATH.
    echo Installez Python depuis https://www.python.org/downloads/
    echo puis relancez ce script.
    pause
    exit /b 1
)

echo [1/4] Verification des dependances...
call :EnsurePackage "PyInstaller" "pyinstaller"
if errorlevel 1 goto :error

call :EnsureOptionalPackage "pygrammalecte" "pygrammalecte"
call :EnsureOptionalPackage "language_tool_python" "language-tool-python"
call :EnsureOptionalPackage "symspellpy" "symspellpy"
call :EnsureOptionalPackage "spellchecker" "pyspellchecker"

REM Hunspell est utile mais pas toujours disponible selon la plateforme.
call :EnsureOptionalPackage "hunspell" "hunspell"
call :EnsureOptionalPackage "cyhunspell" "cyhunspell"

echo.
echo [2/4] Nettoyage des anciens builds...
if exist build rmdir /s /q build
if exist dist rmdir /s /q dist

echo.
echo [3/4] Construction de l'executable (cela peut prendre 1-2 minutes)...
python -m PyInstaller school_helper.spec
if errorlevel 1 (
    echo [ERREUR] La construction a echoue. Voir le message ci-dessus.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo   TERMINE !
echo   Votre executable se trouve dans : dist\SchoolHelper.exe
echo   Copiez tout le dossier dist\ ou juste l'exe pour le partager.
echo ============================================================
pause
exit /b 0

:error
echo.
echo [ERREUR] Une dependance n'a pas pu etre installee.
pause
exit /b 1

:EnsurePackage
set "IMPORT_NAME=%~1"
set "PIP_NAME=%~2"

python -c "import importlib.util, sys; sys.exit(0 if importlib.util.find_spec('%IMPORT_NAME%') is not None else 1)"
if errorlevel 1 (
    echo   Installation de %PIP_NAME%...
    python -m pip install %PIP_NAME%
    if errorlevel 1 exit /b 1
) else (
    echo   %PIP_NAME% deja installe.
)
exit /b 0
