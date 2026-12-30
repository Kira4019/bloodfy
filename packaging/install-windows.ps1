# Bloodfy for Windows via Ubuntu 26.04 on WSL 2.
$ErrorActionPreference = 'Stop'
$version = '1.0.0'
$distro = 'Ubuntu-26.04'
$asset = "bloodfy_${version}_amd64.deb"
$release = "https://github.com/Kira4019/bloodfy/releases/download/v$version"

function Invoke-WSL {
    param([string[]]$Arguments)
    & wsl.exe --distribution $distro @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "O comando no WSL falhou (codigo $LASTEXITCODE)."
    }
}

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    throw 'Ative o WSL 2 e instale o Ubuntu 26.04 antes de continuar.'
}
if ((Invoke-WSL -Arguments @('--exec', 'id', '-u')) -eq '0') {
    throw 'Abra o Ubuntu uma vez e configure um usuario comum antes de instalar.'
}
if ((Invoke-WSL -Arguments @('--exec', 'uname', '-m')) -ne 'x86_64') {
    throw 'Este pacote precisa de Ubuntu x86_64.'
}
Invoke-WSL -Arguments @('--exec', 'test', '-d', '/mnt/wslg')

$work = Join-Path ([IO.Path]::GetTempPath()) ('bloodfy-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null
try {
    $package = Join-Path $work $asset
    $manifest = Join-Path $work 'SHA256SUMS'
    Invoke-WebRequest -UseBasicParsing -Uri "$release/$asset" -OutFile $package
    Invoke-WebRequest -UseBasicParsing -Uri "$release/SHA256SUMS" -OutFile $manifest
    $escapedAsset = [regex]::Escape($asset)
    $match = Select-String -LiteralPath $manifest -Pattern "^([a-f0-9]{64})  $escapedAsset$"
    $actual = (Get-FileHash -LiteralPath $package -Algorithm SHA256).Hash
    if (-not $match -or $actual -ine $match.Matches[0].Groups[1].Value) {
        throw 'O SHA-256 do pacote baixado diverge do publicado.'
    }

    $linuxPackage = Invoke-WSL -Arguments @('--exec', 'wslpath', '-a', '-u', $package)
    $linuxWork = Invoke-WSL -Arguments @('--exec', 'mktemp', '-d')
    try {
        $stagedPackage = "$linuxWork/$asset"
        Invoke-WSL -Arguments @('--exec', 'cp', '--', $linuxPackage, $stagedPackage)
        Invoke-WSL -Arguments @('--exec', 'chmod', '755', $linuxWork)
        Invoke-WSL -Arguments @('--exec', 'chmod', '644', $stagedPackage)
        Invoke-WSL -Arguments @('--user', 'root', '--exec', 'apt-get', 'update')
        Invoke-WSL -Arguments @('--user', 'root', '--exec', 'apt-get', 'install', '-y', $stagedPackage)
    } finally {
        Invoke-WSL -Arguments @('--exec', 'rm', '-rf', '--', $linuxWork)
    }
    Invoke-WSL -Arguments @('--exec', 'bloodfy', '--help')
    Write-Host 'Bloodfy instalado. Abra o aplicativo pelo menu Iniciar ou pelo comando abaixo.'
    Write-Host "wsl.exe -d $distro --exec bloodfy"
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
