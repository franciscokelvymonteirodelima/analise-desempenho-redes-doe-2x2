@echo off
cls
echo ===================================================
echo     AUTOMACAO AVANCADA IPERF3 (COLETA MATRIZ 2x2)   
echo ===================================================
echo.

set IP_VM=192.168.100.130
set IPERF_PATH=C:\iperf3

set /p FILA="Digite a disciplina de fila (droptail ou red): "
set /p TAM_PACOTE="Digite o tamanho do pacote em bytes (1500 ou 512): "

set CENARIO=%FILA%_%TAM_PACOTE%

echo.
echo Criando pastas para salvar resultados do cenario %CENARIO%...
mkdir C:\iperf3\resultados_%CENARIO%\json
echo.

echo Iniciando as 30 repeticoes para o cenario %CENARIO%...
echo.

set IPERF_ARGS=-c %IP_VM% -J
if "%TAM_PACOTE%"=="512" (
    set IPERF_ARGS=-c %IP_VM% -M 512 -J
)

for /L %%i in (1,1,30) do (
   echo Rodando rodada %%i de 30...
   %IPERF_PATH%\iperf3.exe %IPERF_ARGS% > C:\iperf3\resultados_%CENARIO%\json\teste_%%i.json
   timeout /t 2 >nul
)

echo.
echo ===================================================
echo   COLETA CONCLUIDA! Dados salvos na pasta resultados_%CENARIO%
echo ===================================================
pause