# Automatiza I01-I05 del lab Nodo Ruta (Windows PowerShell).
# No sustituye entender las pruebas: solo evita repetir comandos a mano.
# Uso (desde la carpeta del proyecto):
#   powershell -ExecutionPolicy Bypass -File scripts\pruebas.ps1

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$Compose = "ayuda_opcional/compose.yaml"
$Url = "http://127.0.0.1:8090/pedidos"
$Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$Ev = "evidencias/auto_$Stamp"
New-Item -ItemType Directory -Force -Path $Ev | Out-Null

function Say($msg) {
    Write-Host ""
    Write-Host "=== $msg ===" -ForegroundColor Cyan
    Write-Host ("Hora: " + (Get-Date -Format "HH:mm:ss"))
}

function Invoke-Verify {
    param(
        [string]$ArgsLine,
        [switch]$AllowFail
    )
    $cmd = "python scripts/verificar_servicio.py $ArgsLine"
    Write-Host $cmd
    cmd /c $cmd
    $code = $LASTEXITCODE
    if (-not $AllowFail -and $code -ne 0) {
        throw "verificar_servicio fallo con codigo $code"
    }
    if ($AllowFail) {
        Write-Host "(fallo esperado OK, codigo=$code)" -ForegroundColor Yellow
    }
}

function Wait-Healthy {
    param([string]$Service = "app1", [int]$Seconds = 60)
    for ($i = 0; $i -lt $Seconds; $i += 5) {
        $line = docker compose -f $Compose ps --format json $Service 2>$null
        if ($line -match "healthy") { return }
        Start-Sleep -Seconds 5
    }
    docker compose -f $Compose ps
    throw "Timeout esperando healthy: $Service"
}

Say "Preflight: stack up"
docker compose -f $Compose ps
if (-not (docker compose -f $Compose ps --status running -q)) {
    Say "Levantando stack"
    docker compose -f $Compose up -d --build
}
Wait-Healthy "app1"
Wait-Healthy "app2"

Say "I01 ambas instancias"
Invoke-Verify "$Url --esperadas app1,app2 --salida $Ev/i01_inicio.json"

Say "I02 stop app1"
docker compose -f $Compose stop app1
Invoke-Verify "$Url --esperadas app2 --salida $Ev/i02_fallo_app1.json"

Say "I03 start app1"
docker compose -f $Compose start app1
Wait-Healthy "app1"
Invoke-Verify "$Url --esperadas app1,app2 --salida $Ev/i03_recupera_app1.json"

Say "I04 force-recreate app1"
docker compose -f $Compose up -d --force-recreate app1
Wait-Healthy "app1"
Invoke-Verify "$Url --esperadas app1,app2 --salida $Ev/i04_despues_recreate.json"

Say "I05 respaldar"
python scripts/datos.py respaldar
$Backup = Get-ChildItem "respaldos\*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $Backup) { throw "No se encontro respaldo en respaldos/" }
Write-Host ("Respaldo usado: " + $Backup.FullName)

Say "I05 simular-error (se espera REVISAR)"
python scripts/datos.py simular-error
Invoke-Verify "$Url --salida $Ev/i05_error_datos.json" -AllowFail

Say "I05 restaurar"
python scripts/datos.py restaurar --respaldo ("respaldos/" + $Backup.Name)
Invoke-Verify "$Url --esperadas app1,app2 --salida $Ev/i05_despues_restaurar.json"

Say "FIN OK"
Write-Host "Evidencias en $Ev"
Write-Host "Logs utiles: docker compose -f $Compose logs --tail 50"
exit 0
