# Lightweight local validation for the SOC lab repo (Windows PowerShell)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$required = @(
  'README.md','PROJECT_OVERVIEW.md','ARCHITECTURE.md','NETWORK_DESIGN.md','INSTALLATION.md','DEPLOYMENT.md',
  'CONFIGURATION.md','WAZUH_DETECTION_RULES.md','SURICATA_RULES.md','INCIDENT_RESPONSE.md','THREAT_INTELLIGENCE.md',
  'TESTING.md','TROUBLESHOOTING.md','SECURITY.md','.gitignore','.env.example','LICENSE',
  'REQUIREMENTS.md','PREREQUISITES.md','RESOURCE_PLANNING.md','PORTS_AND_NETWORK.md','COST_ESTIMATION.md','PROJECT_SCOPE.md',
  'configs/wazuh/local_rules.xml','configs/wazuh/ossec-manager.conf','configs/suricata/suricata.yaml','configs/suricata/rules/local.rules',
  'configs/tailscale/acl-policy.json',
  'integrations/misp/enrich_ioc.py','integrations/iris/create_case.py','integrations/iris/case-template.json',
  'integrations/virustotal/vt_lookup.py','integrations/abuseipdb/abuseipdb_lookup.py','integrations/otx/otx_lookup.py'
)

$missing = @()
foreach ($f in $required) {
  if (-not (Test-Path (Join-Path $root $f))) { $missing += $f }
}

if ($missing.Count -gt 0) {
  Write-Host "MISSING FILES:" -ForegroundColor Red
  $missing | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
  exit 1
}
Write-Host "Required files: OK" -ForegroundColor Green

# XML parse check
try {
  [xml]$xml = Get-Content (Join-Path $root 'configs/wazuh/local_rules.xml') -Raw
  Write-Host "Wazuh local_rules.xml XML parse: OK" -ForegroundColor Green
} catch {
  Write-Host "Wazuh local_rules.xml XML parse: FAIL - $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}

# JSON parse checks
$jsonFiles = @('integrations/iris/case-template.json','configs/tailscale/acl-policy.json')
foreach ($j in $jsonFiles) {
  try {
    Get-Content (Join-Path $root $j) -Raw | ConvertFrom-Json | Out-Null
    Write-Host "$j JSON parse: OK" -ForegroundColor Green
  } catch {
    Write-Host "$j JSON parse: FAIL - $($_.Exception.Message)" -ForegroundColor Red
    exit 1
  }
}

# Secret pattern scan (basic)
$patterns = @('ghp_[A-Za-z0-9]{36}','gho_[A-Za-z0-9]{36}','-----BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY-----','tskey-auth-[A-Za-z0-9_-]{10,}')
$hits = @()
Get-ChildItem -Recurse -File | Where-Object { $_.FullName -notmatch '\\.git\\' -and $_.Name -ne 'validate-repo.ps1' -and $_.Name -ne 'scan-secrets.sh' } | ForEach-Object {
  $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
  foreach ($p in $patterns) {
    if ($content -match $p) { $hits += "$($_.FullName): $p" }
  }
}
if ($hits.Count -gt 0) {
  Write-Host "Potential secrets found:" -ForegroundColor Red
  $hits | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
  exit 1
}
Write-Host "Basic secret scan: OK" -ForegroundColor Green

# .env must not exist tracked
if (Test-Path (Join-Path $root '.env')) {
  Write-Host "WARNING: .env exists locally (should not be committed)" -ForegroundColor Yellow
}

Write-Host "All local validations passed." -ForegroundColor Green

