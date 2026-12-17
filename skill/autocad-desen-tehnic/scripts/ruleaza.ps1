<#
  ruleaza.ps1 - ruleaza un script de desen AutoLISP in AutoCAD-ul deschis (prin COM).

  Fisierul -Desen trebuie sa defineasca (defun desen () ...).
  Biblioteca dt-lib.lsp si modulele dt-electric.lsp / dt-cctv.lsp se incarca automat.

  Exemple:
    .\ruleaza.ps1 -Desen C:\lucru\plan.lsp -Nou -Salveaza C:\lucru\plan.dwg -Pdf C:\lucru\plan   # -> plan_<PLANSA>.pdf
    .\ruleaza.ps1 -Desen C:\lucru\plan.lsp            # in desenul activ
#>
param(
  [Parameter(Mandatory = $true)][string]$Desen,
  [string]$Salveaza,
  [string]$Pdf,
  [switch]$Nou,
  [int]$Timeout = 300
)
$ErrorActionPreference = 'Stop'

function Get-LispPath([string]$p) { [IO.Path]::GetFullPath($p).Replace('\', '/') }

function Invoke-Retry([scriptblock]$sb) {
  for ($i = 0; $i -lt 60; $i++) {
    try { return & $sb } catch {
      if ($_.Exception.Message -match 'rejected|busy|0x80010001|0x8001010A|RPC_E') { Start-Sleep -Milliseconds 500 }
      else { throw }
    }
  }
  throw 'AutoCAD nu raspunde (ocupat).'
}

# 1. conectare la AutoCAD (sau pornire)
try {
  $acad = [Runtime.InteropServices.Marshal]::GetActiveObject('AutoCAD.Application')
} catch {
  Write-Host 'AutoCAD nu ruleaza - il pornesc...'
  $acad = New-Object -ComObject AutoCAD.Application
  $acad.Visible = $true
}
Invoke-Retry { $null = $acad.Documents.Count }

# 2. documentul
if ($Nou -or (Invoke-Retry { $acad.Documents.Count }) -eq 0) {
  $doc = Invoke-Retry { $acad.Documents.Add('acadiso.dwt') }
  Start-Sleep -Seconds 2
  Invoke-Retry { $doc.Activate() } | Out-Null
} else {
  $doc = Invoke-Retry { $acad.ActiveDocument }
}

# 3. comanda LISP
$root = Split-Path $PSScriptRoot -Parent
$log = Join-Path $env:TEMP ('dt_' + [guid]::NewGuid().ToString('N') + '.log')
$cmd = "(setq dt:*log* `"$(Get-LispPath $log)`") "
$cmd += "(load `"$(Get-LispPath (Join-Path $root 'lisp\dt-lib.lsp'))`") "
foreach ($m in 'dt-electric.lsp', 'dt-cctv.lsp') {
  $f = Join-Path $root "lisp\$m"
  if (Test-Path $f) { $cmd += "(load `"$(Get-LispPath $f)`") " }
}
$cmd += "(load `"$(Get-LispPath $Desen)`") (dt:executa 'desen) "
$cmd += "(dt:sterge-layouturi-goale) "
if ($Salveaza) { $cmd += "(dt:salveaza `"$(Get-LispPath $Salveaza)`") " }
if ($Pdf) {
  $base = $Pdf -replace '\.pdf$', ''
  $cmd += "(dt:pdf-toate `"$(Get-LispPath $base)`") "   # un PDF pe plansa: <baza>_<layout>.pdf
}
$cmd += "(dt:log `"GATA`") "

Invoke-Retry { $doc.SendCommand($cmd + "`n") } | Out-Null

# 4. asteptare + raport
$sw = [Diagnostics.Stopwatch]::StartNew()
while ($sw.Elapsed.TotalSeconds -lt $Timeout) {
  if ((Test-Path $log) -and ((Get-Content $log -Raw) -match 'GATA')) { break }
  Start-Sleep -Milliseconds 700
}
if (Test-Path $log) { $out = Get-Content $log -Raw; Write-Output $out; Remove-Item $log -ErrorAction SilentlyContinue }
else { $out = ''; Write-Output 'Nu am primit raport de la AutoCAD (verifica linia de comanda din AutoCAD).' }
if ($sw.Elapsed.TotalSeconds -ge $Timeout) { Write-Output "TIMEOUT dupa $Timeout s"; exit 2 }
if ($out -match 'EROARE') { exit 1 }

