# Gera o MSIX sem assinatura (a loja assina). Uso: empacotar.ps1 PASTA SAIDA.msix   (precisa do Windows SDK)
param($Pasta, $Saida)
$ErrorActionPreference = 'Stop'
$Pasta = (Resolve-Path $Pasta).Path
$sdk = (Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\10.*\x64\makepri.exe' | Sort-Object { [version]$_.Directory.Parent.Name } | Select-Object -Last 1).DirectoryName
$cfg = Join-Path $env:TEMP 'priconfig.xml'
& "$sdk\makepri.exe" createconfig /cf $cfg /dq pt-BR /pv 10.0.0 /o; if ($LASTEXITCODE) { throw 'makepri createconfig' }
# um resources.pri só: pacotes de recurso separados só existem em bundle
$x = [xml](Get-Content $cfg); $p = $x.SelectSingleNode('//packaging'); if ($p) { [void]$p.ParentNode.RemoveChild($p) }; $x.Save($cfg)
& "$sdk\makepri.exe" new /pr $Pasta /cf $cfg /mn "$Pasta\AppxManifest.xml" /of "$Pasta\resources.pri" /o; if ($LASTEXITCODE) { throw 'makepri new' }
& "$sdk\makeappx.exe" pack /d $Pasta /p $Saida /o; if ($LASTEXITCODE) { throw 'makeappx' }
