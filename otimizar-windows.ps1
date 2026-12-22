#Requires -RunAsAdministrator
# Politicas de grupo do video "SO CONSIGO USAR O WINDOWS 11 ASSIM!" (canal 1155 do ET).
# Funciona em Windows 10 e 11: Home, Pro, Enterprise, LTSC e IoT LTSC.
# Detecta a versao sozinho e aplica so o que existe nela.
#
# Aplicar:   aplicar.bat   (ou: powershell -ExecutionPolicy Bypass -File .\otimizar-windows.ps1)
# Desfazer:  desfazer.bat  (ou: ... -File .\otimizar-windows.ps1 -Desfazer)
param([switch]$Desfazer)
$ErrorActionPreference = 'Stop'

$backup = Join-Path $PSScriptRoot 'politicas-backup.csv'
$M = 'HKLM:\SOFTWARE\Policies\Microsoft'
$W = "$M\Windows"

# Para pular um item, coloque # no inicio da linha.
$politicas = @(
    # Coleta de dados: diagnostico desativado (0 so vale em Enterprise/IoT/Education/Server)
    ,("$W\DataCollection", 'AllowTelemetry', 0)

    # Compatibilidade de aplicativos
    ,("$W\AppCompat", 'AITEnable', 0)                          # telemetria de aplicativos
    ,("$W\AppCompat", 'DisableEngine', 1)                      # mecanismo de compatibilidade (pode quebrar jogo/programa antigo)
    ,("$W\AppCompat", 'DisablePCA', 1)                         # auxiliar de compatibilidade de programa
    ,("$W\AppCompat", 'DisableInventory', 1)                   # coletor de inventario
    ,("$W\AppCompat", 'SbEnable', 0)                           # SwitchBack
    ,("$W\AppCompat", 'DisableUAR', 1)                         # gravador de passos

    # Conteudo de nuvem
    ,("$W\CloudContent", 'DisableCloudOptimizedContent', 1)
    ,("$W\CloudContent", 'DisableConsumerAccountStateContent', 1)
    ,("$W\CloudContent", 'DisableSoftLanding', 1)              # dicas do Windows
    ,("$W\CloudContent", 'DisableWindowsConsumerFeatures', 1)

    # Fala, instalacao por push, Localizar Meu Dispositivo
    ,("$M\Speech", 'AllowSpeechModelUpdate', 0)
    ,("$M\PushToInstall", 'DisablePushToInstall', 1)
    ,("$M\FindMyDevice", 'AllowFindMyDevice', 0)

    # Local e sensores
    ,("$W\LocationAndSensors", 'DisableWindowsLocationProvider', 1)
    ,("$W\LocationAndSensors", 'DisableLocation', 1)
    ,("$W\LocationAndSensors", 'DisableSensors', 1)            # notebook/tablet com giroscopio: comente esta linha

    # Loja: sem download/instalacao automatica de atualizacoes
    ,("$M\WindowsStore", 'AutoDownload', 2)

    # Edge: o video usa as politicas do Edge antigo; esta e a equivalente do Edge Chromium
    ,("$M\Edge", 'StartupBoostEnabled', 0)

    # Pesquisa
    ,("$W\Windows Search", 'AllowCortana', 0)
    ,("$W\Windows Search", 'AllowCloudSearch', 0)
    ,("$W\Windows Search", 'EnableDynamicContentInWSB', 0)     # destaques da pesquisa
    ,("$W\Windows Search", 'AllowSearchToUseLocation', 0)
    ,("$W\Windows Search", 'AlwaysUseAutoLangDetection', 0)    # tem arquivos em varios idiomas? comente
    ,("$W\Windows Search", 'ConnectedSearchPrivacy', 3)        # 3 = informacoes anonimas
    ,("$W\Windows Search", 'PreventIndexOnBattery', 1)        # notebook: nao indexar na bateria (opcional no video)

    # Privacidade de aplicativos (2 = forcar negacao)
    ,("$W\AppPrivacy", 'LetAppsRunInBackground', 2)
    ,("$W\AppPrivacy", 'LetAppsAccessBackgroundSpatialPerception', 2)

    # Relatorio de erros
    ,("$W\Windows Error Reporting", 'Disabled', 1)
    ,("$W\Windows Error Reporting", 'LoggingDisabled', 1)

    # Nao sincronizar configuracoes com a conta Microsoft
    ,("$W\SettingSync", 'DisableSettingSync', 2)
    ,("$W\SettingSync", 'DisableSettingSyncUserOverride', 1)

    # Windows Update: 2 = avisar antes de baixar e instalar
    ,("$W\WindowsUpdate\AU", 'NoAutoUpdate', 0)
    ,("$W\WindowsUpdate\AU", 'AUOptions', 2)
    # Esconde as notificacoes de update, exceto avisos de reinicio
    ,("$W\WindowsUpdate", 'SetUpdateNotificationLevel', 1)
    ,("$W\WindowsUpdate", 'UpdateNotificationLevel', 1)

    # Menu Iniciar: nao manter historico de documentos recentes
    ,('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer', 'NoRecentDocsHistory', 1)

    # Perfis de usuario: ID de anuncio desligado
    ,("$W\AdvertisingInfo", 'DisabledByGroupPolicy', 1)

    # Politicas de SO: historico de atividades e area de transferencia entre dispositivos
    ,("$W\System", 'EnableActivityFeed', 0)
    ,("$W\System", 'PublishUserActivities', 0)
    ,("$W\System", 'UploadUserActivities', 0)
    ,("$W\System", 'AllowCrossDeviceClipboard', 0)

    # OPCIONAL: ele mostra no video, mas NAO ativa. Tire o # para usar.
    # ,("$W\WindowsUpdate", 'ExcludeWUDriversInQualityUpdate', 1) # nao baixar drivers pelo Windows Update
)

$nt = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$win11 = [int]$nt.CurrentBuildNumber -ge 22000
Write-Host "Detectado: $($nt.ProductName) / $($nt.EditionID) / build $($nt.CurrentBuildNumber)"
if ($nt.EditionID -match '^(Core|Professional)') {
    Write-Host 'Aviso: em Home/Pro, AllowTelemetry=0 vale como 1 (minimo permitido nessas edicoes).' -ForegroundColor Yellow
}

if ($win11) {
    $politicas += @(
        ,("$M\Dsh", 'AllowNewsAndInterests', 0)                # widgets
        ,("$W\WindowsAI", 'DisableClickToDo', 1)               # Click to Do
        ,("$W\WindowsAI", 'DisableSettingsAgent', 1)           # pesquisa com IA nas Configuracoes
    )
} else {
    $politicas += ,("$W\Windows Feeds", 'EnableFeeds', 0)      # Noticias e interesses (equivale aos widgets)
}

if ($Desfazer) {
    if (-not (Test-Path $backup)) { throw "Backup nao encontrado: $backup" }
    foreach ($b in Import-Csv $backup) {
        if ($b.Antes -ne '') { Set-ItemProperty -LiteralPath $b.Chave -Name $b.Nome -Value ([int]$b.Antes) -Type DWord }
        elseif (Test-Path -LiteralPath $b.Chave) { Remove-ItemProperty -LiteralPath $b.Chave -Name $b.Nome -ErrorAction SilentlyContinue }
    }
    Remove-Item $backup
    Write-Host 'Valores anteriores restaurados. Reinicie o PC.' -ForegroundColor Green
    return
}

# Guarda os valores originais; rodar de novo so acrescenta itens que ainda nao estao no backup.
$salvos = @(if (Test-Path $backup) { Import-Csv $backup })
$novos = @(foreach ($p in $politicas) {
    if ($salvos | Where-Object { $_.Chave -eq $p[0] -and $_.Nome -eq $p[1] }) { continue }
    $atual = Get-ItemProperty -LiteralPath $p[0] -Name $p[1] -ErrorAction SilentlyContinue
    [pscustomobject]@{ Chave = $p[0]; Nome = $p[1]; Antes = if ($atual) { $atual.($p[1]) } else { '' } }
})
$salvos + $novos | Export-Csv $backup -NoTypeInformation -Encoding UTF8

foreach ($p in $politicas) {
    if (-not (Test-Path -LiteralPath $p[0])) { New-Item -Path $p[0] -Force | Out-Null }
    Set-ItemProperty -LiteralPath $p[0] -Name $p[1] -Value $p[2] -Type DWord
    if ((Get-ItemProperty -LiteralPath $p[0] -Name $p[1]).($p[1]) -ne $p[2]) { throw "Falhou: $($p[0])\$($p[1])" }
    Write-Host "OK  $($p[1]) = $($p[2])"
}
Write-Host "`n$($politicas.Count) valores aplicados. Reinicie o PC." -ForegroundColor Green
