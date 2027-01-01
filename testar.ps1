# Assina uma cópia com certificado de teste, instala, abre pelo menu e por duplo clique, e roda o kit de certificação.
# Uso: testar.ps1 PACOTE.msix GIBI.cbz PASTA_RESULTADO
param($Msix, $Gibi, $Res)
$ErrorActionPreference = 'Stop'; New-Item -ItemType Directory -Force $Res | Out-Null
$Res = (Resolve-Path $Res).Path; $Gibi = (Resolve-Path $Gibi).Path
Start-Transcript "$Res\teste.txt" | Out-Null
$sdk = (Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\10.*\x64\signtool.exe' | Sort-Object { [version]$_.Directory.Parent.Name } | Select-Object -Last 1).FullName
$pub = 'CN=1C4D1EAC-C527-4BE7-BDAD-E01BB013DC76'; $pfn = 'Splashyy.MeuGibi_dnw4sq7w86mm4'
$c = New-SelfSignedCertificate -Type Custom -Subject $pub -KeyUsage DigitalSignature -CertStoreLocation Cert:\CurrentUser\My -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
Export-Certificate -Cert $c -FilePath "$env:TEMP\t.cer" | Out-Null; Import-Certificate "$env:TEMP\t.cer" -CertStoreLocation Cert:\LocalMachine\TrustedPeople | Out-Null
Copy-Item $Msix "$env:TEMP\t.msix" -Force; & $sdk sign /fd SHA256 /sha1 $c.Thumbprint "$env:TEMP\t.msix"; if ($LASTEXITCODE) { throw 'signtool' }
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
function Foto($n) { $b = [System.Windows.Forms.SystemInformation]::VirtualScreen; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size); $i.Save("$Res\$n.png") }
function Janela { Get-Process gibi -ErrorAction SilentlyContinue | Select-Object Id, MainWindowTitle, Path | Format-List | Out-String | Write-Host }
Add-AppxPackage "$env:TEMP\t.msix"; Get-AppxPackage Splashyy.MeuGibi | Format-List Name, Version, PackageFamilyName, Status, SignatureKind, InstallLocation
"familia confere: $((Get-AppxPackage Splashyy.MeuGibi).PackageFamilyName -eq $pfn)"
explorer.exe "shell:AppsFolder\$pfn!Gibi"; Start-Sleep 20; 'aberto pelo menu:'; Janela; Foto 'menu'
Get-Process gibi -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 3
Invoke-Item $Gibi; Start-Sleep 20; 'aberto pelo arquivo:'; Janela; Foto 'arquivo'
'dados gravados:'; Get-ChildItem "$env:LOCALAPPDATA\Packages\$pfn\LocalCache" -Recurse -File -ErrorAction SilentlyContinue | Where-Object FullName -Match 'gibi.leitor' | Where-Object FullName -NotMatch 'EBWebView' | Select-Object -First 15 -ExpandProperty FullName
Get-Process gibi -ErrorAction SilentlyContinue | Stop-Process -Force
$cert = 'C:\Program Files (x86)\Windows Kits\10\App Certification Kit\appcert.exe'
if (Test-Path $cert) { & $cert reset | Out-Null; & $cert test -appxpackagepath "$env:TEMP\t.msix" -reportoutputpath "$Res\certificacao.xml" | Select-Object -Last 15 } else { 'kit de certificação ausente' }
Get-AppxPackage Splashyy.MeuGibi | Remove-AppxPackage; "removido: $(-not (Get-AppxPackage Splashyy.MeuGibi))"
Stop-Transcript | Out-Null
