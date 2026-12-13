# Number-LabDocs.ps1
# Renames each lab's documents so they sort in reading order (01 ..., 02 ..., answer key last).
# Run from the ROOT of the AegisForge-Labs repo (the folder that contains "labs"), AFTER the
# file contents have been updated (that is already done). Uses "git mv" so history is kept.
# Safe to run twice: anything already renamed is skipped.

$ErrorActionPreference = "Stop"
if (-not (Test-Path -LiteralPath "labs") -or -not (Test-Path -LiteralPath ".git")) {
    throw "Run this from the repository root (the folder that contains 'labs' and '.git')."
}

$moves = @(
    @("labs/Cybersecurity/Alert Triage Shift/Triage Method.md", "labs/Cybersecurity/Alert Triage Shift/01 Triage Method.md"),
    @("labs/Cybersecurity/Alert Triage Shift/Shift Guide.md", "labs/Cybersecurity/Alert Triage Shift/02 Shift Guide.md"),
    @("labs/Cybersecurity/Alert Triage Shift/Ticket Template.md", "labs/Cybersecurity/Alert Triage Shift/03 Ticket Template.md"),
    @("labs/Cybersecurity/Alert Triage Shift/Shift Answer Key.md", "labs/Cybersecurity/Alert Triage Shift/04 Shift Answer Key.md"),
    @("labs/Cybersecurity/Build the SIEM/SIEM Lab Guide.md", "labs/Cybersecurity/Build the SIEM/01 SIEM Lab Guide.md"),
    @("labs/Cybersecurity/Build the SIEM/Source Register Template.md", "labs/Cybersecurity/Build the SIEM/02 Source Register Template.md"),
    @("labs/Cybersecurity/Build the SIEM/Sample Source Register (DRAFT).md", "labs/Cybersecurity/Build the SIEM/03 Sample Source Register (DRAFT).md"),
    @("labs/Cybersecurity/Phishing Investigation Challenge/Phishing Primer.md", "labs/Cybersecurity/Phishing Investigation Challenge/01 Phishing Primer.md"),
    @("labs/Cybersecurity/Phishing Investigation Challenge/Phishing Guide.md", "labs/Cybersecurity/Phishing Investigation Challenge/02 Phishing Guide.md"),
    @("labs/Cybersecurity/Phishing Investigation Challenge/Phishing Report Template.md", "labs/Cybersecurity/Phishing Investigation Challenge/03 Phishing Report Template.md"),
    @("labs/Cybersecurity/Phishing Investigation Challenge/Phishing Answer Key.md", "labs/Cybersecurity/Phishing Investigation Challenge/04 Phishing Answer Key.md"),
    @("labs/Networking/Detection and Beaconing Challenge/Detection Lab Setup.md", "labs/Networking/Detection and Beaconing Challenge/01 Detection Lab Setup.md"),
    @("labs/Networking/Detection and Beaconing Challenge/What Is a Beacon.md", "labs/Networking/Detection and Beaconing Challenge/02 What Is a Beacon.md"),
    @("labs/Networking/Detection and Beaconing Challenge/Suricata Rule Primer.md", "labs/Networking/Detection and Beaconing Challenge/03 Suricata Rule Primer.md"),
    @("labs/Networking/Detection and Beaconing Challenge/Detection Checklist.md", "labs/Networking/Detection and Beaconing Challenge/04 Detection Checklist.md"),
    @("labs/Networking/Detection and Beaconing Challenge/Detection Report Template.md", "labs/Networking/Detection and Beaconing Challenge/05 Detection Report Template.md"),
    @("labs/Networking/Detection and Beaconing Challenge/Answer Key.md", "labs/Networking/Detection and Beaconing Challenge/06 Answer Key.md"),
    @("labs/Networking/Firewall Rule-Base Audit Challenge/Firewall Audit Concepts.md", "labs/Networking/Firewall Rule-Base Audit Challenge/01 Firewall Audit Concepts.md"),
    @("labs/Networking/Firewall Rule-Base Audit Challenge/Intended Policy.md", "labs/Networking/Firewall Rule-Base Audit Challenge/02 Intended Policy.md"),
    @("labs/Networking/Firewall Rule-Base Audit Challenge/Audit Checklist.md", "labs/Networking/Firewall Rule-Base Audit Challenge/03 Audit Checklist.md"),
    @("labs/Networking/Firewall Rule-Base Audit Challenge/Audit Report Template.md", "labs/Networking/Firewall Rule-Base Audit Challenge/04 Audit Report Template.md"),
    @("labs/Networking/Firewall Rule-Base Audit Challenge/Auditor's Key.md", "labs/Networking/Firewall Rule-Base Audit Challenge/05 Auditor's Key.md"),
    @("labs/Networking/Network Segmentation Labs/Segmentation Lab Primer.md", "labs/Networking/Network Segmentation Labs/01 Segmentation Lab Primer.md"),
    @("labs/Networking/Network Segmentation Labs/Segmentation Lab Environment Setup.md", "labs/Networking/Network Segmentation Labs/02 Segmentation Lab Environment Setup.md"),
    @("labs/Networking/Network Segmentation Labs/Segmentation Lab Guide.md", "labs/Networking/Network Segmentation Labs/03 Segmentation Lab Guide.md"),
    @("labs/Networking/Network Segmentation Labs/Segmentation Lab Troubleshooting.md", "labs/Networking/Network Segmentation Labs/04 Segmentation Lab Troubleshooting.md"),
    @("labs/Networking/Network Segmentation Labs/Segmentation Lab Answer Key.md", "labs/Networking/Network Segmentation Labs/05 Segmentation Lab Answer Key.md"),
    @("labs/Networking/Network Sensor Challenge/Sentry Setup.md", "labs/Networking/Network Sensor Challenge/01 Sentry Setup.md"),
    @("labs/Networking/Network Sensor Challenge/Sentry Guide.md", "labs/Networking/Network Sensor Challenge/02 Sentry Guide.md"),
    @("labs/Networking/Network Sensor Challenge/Sensor Report Template.md", "labs/Networking/Network Sensor Challenge/03 Sensor Report Template.md"),
    @("labs/Networking/Network Sensor Challenge/Sentry Answer Key.md", "labs/Networking/Network Sensor Challenge/04 Sentry Answer Key.md"),
    @("labs/Networking/OPNsense Benchmark Challenge/Benchmark Checklist.md", "labs/Networking/OPNsense Benchmark Challenge/01 Benchmark Checklist.md"),
    @("labs/Networking/OPNsense Benchmark Challenge/Benchmark Worksheet.md", "labs/Networking/OPNsense Benchmark Challenge/02 Benchmark Worksheet.md"),
    @("labs/Networking/OPNsense Benchmark Challenge/Benchmark Report Template.md", "labs/Networking/OPNsense Benchmark Challenge/03 Benchmark Report Template.md"),
    @("labs/Networking/OPNsense Benchmark Challenge/Sample Report (DRAFT).md", "labs/Networking/OPNsense Benchmark Challenge/04 Sample Report (DRAFT).md"),
    @("labs/Networking/VPN Challenge/Outpost Setup.md", "labs/Networking/VPN Challenge/01 Outpost Setup.md"),
    @("labs/Networking/VPN Challenge/Outpost Guide.md", "labs/Networking/VPN Challenge/02 Outpost Guide.md"),
    @("labs/Networking/VPN Challenge/VPN Report Template.md", "labs/Networking/VPN Challenge/03 VPN Report Template.md"),
    @("labs/Networking/VPN Challenge/Outpost Answer Key.md", "labs/Networking/VPN Challenge/04 Outpost Answer Key.md"),
    @("labs/Systems Administration/Fortifying AD Labs/Fortifying AD Lab Environment Setup.md", "labs/Systems Administration/Fortifying AD Labs/01 Fortifying AD Lab Environment Setup.md"),
    @("labs/Systems Administration/Fortifying AD Labs/Fortifying AD Legacy Field Guide.md", "labs/Systems Administration/Fortifying AD Labs/02 Fortifying AD Legacy Field Guide.md"),
    @("labs/Systems Administration/Fortifying AD Labs/Fortifying AD Lab Guide.md", "labs/Systems Administration/Fortifying AD Labs/03 Fortifying AD Lab Guide.md"),
    @("labs/Systems Administration/Fortifying AD Labs/Fortifying AD Lab Troubleshooting.md", "labs/Systems Administration/Fortifying AD Labs/04 Fortifying AD Lab Troubleshooting.md"),
    @("labs/Systems Administration/Fortifying AD Labs/Fortifying AD Report Template.md", "labs/Systems Administration/Fortifying AD Labs/05 Fortifying AD Report Template.md"),
    @("labs/Systems Administration/Fortifying AD Labs/Fortifying AD Lab Answer Key.md", "labs/Systems Administration/Fortifying AD Labs/06 Fortifying AD Lab Answer Key.md"),
    @("labs/Systems Administration/Hardening Challenge/Hardening Checklist.md", "labs/Systems Administration/Hardening Challenge/01 Hardening Checklist.md"),
    @("labs/Systems Administration/Hardening Challenge/Hardening Report Template.md", "labs/Systems Administration/Hardening Challenge/02 Hardening Report Template.md"),
    @("labs/Systems Administration/Linux Labs/AlmaLinux VirtualBox Setup Guide.md", "labs/Systems Administration/Linux Labs/01 AlmaLinux VirtualBox Setup Guide.md"),
    @("labs/Systems Administration/Linux Labs/Linux Administration Lab Guide.md", "labs/Systems Administration/Linux Labs/02 Linux Administration Lab Guide.md"),
    @("labs/Systems Administration/Linux Labs/Linux Commands Cheat Sheet.md", "labs/Systems Administration/Linux Labs/03 Linux Commands Cheat Sheet.md"),
    @("labs/Systems Administration/Linux Labs/Linux Regex and grep Cheat Sheet.md", "labs/Systems Administration/Linux Labs/04 Linux Regex and grep Cheat Sheet.md"),
    @("labs/Systems Administration/Linux Labs/Linux Administration Lab Answer Key.md", "labs/Systems Administration/Linux Labs/05 Linux Administration Lab Answer Key.md"),
    @("labs/Systems Administration/Tiered Admin Labs/Tiered Admin Lab Environment Setup.md", "labs/Systems Administration/Tiered Admin Labs/01 Tiered Admin Lab Environment Setup.md"),
    @("labs/Systems Administration/Tiered Admin Labs/Tiered Admin Lab Guide.md", "labs/Systems Administration/Tiered Admin Labs/02 Tiered Admin Lab Guide.md"),
    @("labs/Systems Administration/Tiered Admin Labs/Tiered Admin Lab Answer Key.md", "labs/Systems Administration/Tiered Admin Labs/03 Tiered Admin Lab Answer Key.md"),
    @("labs/Systems Administration/Vulnerability Management Challenge/Scanner Setup Guide.md", "labs/Systems Administration/Vulnerability Management Challenge/01 Scanner Setup Guide.md"),
    @("labs/Systems Administration/Vulnerability Management Challenge/Prioritization Case Studies.md", "labs/Systems Administration/Vulnerability Management Challenge/02 Prioritization Case Studies.md"),
    @("labs/Systems Administration/Vulnerability Management Challenge/Vulnerability Management Checklist.md", "labs/Systems Administration/Vulnerability Management Challenge/03 Vulnerability Management Checklist.md"),
    @("labs/Systems Administration/Vulnerability Management Challenge/Vulnerability Report Template.md", "labs/Systems Administration/Vulnerability Management Challenge/04 Vulnerability Report Template.md"),
    @("labs/Systems Administration/Windows Labs/Windows ISO Setup.md", "labs/Systems Administration/Windows Labs/01 Windows ISO Setup.md"),
    @("labs/Systems Administration/Windows Labs/Windows Domain Setup Guide.md", "labs/Systems Administration/Windows Labs/02 Windows Domain Setup Guide.md"),
    @("labs/Systems Administration/Windows Labs/Windows Administration Lab Guide.md", "labs/Systems Administration/Windows Labs/03 Windows Administration Lab Guide.md"),
    @("labs/Systems Administration/Windows Labs/CMD vs PowerShell Cheat Sheet.md", "labs/Systems Administration/Windows Labs/04 CMD vs PowerShell Cheat Sheet.md"),
    @("labs/Systems Administration/Windows Labs/Windows Administration Lab Answer Key.md", "labs/Systems Administration/Windows Labs/05 Windows Administration Lab Answer Key.md"),
    @("labs/Systems Administration/Wireshark Labs/Wireshark Lab Environment Setup.md", "labs/Systems Administration/Wireshark Labs/01 Wireshark Lab Environment Setup.md"),
    @("labs/Systems Administration/Wireshark Labs/Wireshark Lab Guide.md", "labs/Systems Administration/Wireshark Labs/02 Wireshark Lab Guide.md"),
    @("labs/Systems Administration/Wireshark Labs/Wireshark Cheat Sheet.md", "labs/Systems Administration/Wireshark Labs/03 Wireshark Cheat Sheet.md"),
    @("labs/Systems Administration/Wireshark Labs/Wireshark Lab Answer Key.md", "labs/Systems Administration/Wireshark Labs/04 Wireshark Lab Answer Key.md"),
    @("labs/Lab Foundations/Hardware and Resource Guide.md", "labs/Lab Foundations/01 Hardware and Resource Guide.md"),
    @("labs/Lab Foundations/VirtualBox and GielinorNAT.md", "labs/Lab Foundations/02 VirtualBox and GielinorNAT.md"),
    @("labs/Lab Foundations/Getting the Lab Files.md", "labs/Lab Foundations/03 Getting the Lab Files.md"),
    @("labs/Lab Foundations/Lab Account Standard.md", "labs/Lab Foundations/04 Lab Account Standard.md"),
    @("labs/Lab Foundations/Containers in Five Commands.md", "labs/Lab Foundations/05 Containers in Five Commands.md"),
    @("labs/Lab Foundations/Lab Fleet Catalog.md", "labs/Lab Foundations/06 Lab Fleet Catalog.md"),
    @("labs/Lab Foundations/Address Registry.md", "labs/Lab Foundations/07 Address Registry.md"),
    @("labs/Lab Foundations/Lab Status and Reporting Problems.md", "labs/Lab Foundations/08 Lab Status and Reporting Problems.md")
)

$done = 0; $skipped = 0; $problems = 0
foreach ($m in $moves) {
    $old = $m[0]; $new = $m[1]
    if (Test-Path -LiteralPath $old) {
        if (Test-Path -LiteralPath $new) { Write-Warning "Both exist, skipping: $old"; $problems++; continue }
        git mv -- $old $new
        if ($LASTEXITCODE -ne 0) { Write-Warning "git mv failed: $old"; $problems++; continue }
        $done++
    } elseif (Test-Path -LiteralPath $new) {
        $skipped++
    } else {
        Write-Warning "Not found (old or new): $old"; $problems++
    }
}
Write-Host ""
Write-Host "Renamed: $done   Already done: $skipped   Problems: $problems"

# ---- Check 1: every relative link in every .md file points at something real
$broken = 0
foreach ($f in Get-ChildItem -LiteralPath "labs" -Recurse -Filter *.md -File) {
    $text = [IO.File]::ReadAllText($f.FullName)
    foreach ($mt in [regex]::Matches($text, '\]\(([^)\s]+)\)')) {
        $u = $mt.Groups[1].Value
        if ($u -match '^(https?:|mailto:|#)') { continue }
        $u = [Uri]::UnescapeDataString(($u -split '[#?]')[0])
        if (-not $u) { continue }
        if (-not (Test-Path -LiteralPath (Join-Path $f.DirectoryName $u))) {
            Write-Warning "Broken link in $($f.FullName): $u"; $broken++
        }
    }
}
Write-Host "Broken relative links: $broken"

# ---- Check 2: SHA256SUMS files (text files are hashed with Unix line endings, which is what GitHub serves)
function Get-RepoHash([string]$path) {
    $bytes = [IO.File]::ReadAllBytes($path)
    if ([IO.Path]::GetExtension($path) -in ".md",".sh",".ps1",".nft",".py",".txt",".rules",".svg") {
        $ms = New-Object IO.MemoryStream
        for ($i = 0; $i -lt $bytes.Length; $i++) {
            if ($bytes[$i] -eq 13 -and ($i + 1) -lt $bytes.Length -and $bytes[$i + 1] -eq 10) { continue }
            $ms.WriteByte($bytes[$i])
        }
        $ms.Position = 0
    } else {
        $ms = New-Object IO.MemoryStream(,$bytes)
    }
    (Get-FileHash -InputStream $ms -Algorithm SHA256).Hash.ToLower()
}
$ok = 0; $bad = 0
foreach ($s in Get-ChildItem -LiteralPath "labs" -Recurse -Filter SHA256SUMS -File) {
    foreach ($line in Get-Content -LiteralPath $s.FullName) {
        if ($line -notmatch '^([0-9a-f]{64})  (.+)$') { continue }
        $want = $Matches[1]; $target = Join-Path $s.DirectoryName $Matches[2]
        if (-not (Test-Path -LiteralPath $target)) { Write-Warning "Listed but missing: $target"; $bad++; continue }
        if ((Get-RepoHash $target) -eq $want) { $ok++ } else { Write-Warning "Checksum mismatch: $target"; $bad++ }
    }
}
Write-Host "Checksums OK: $ok   Problems: $bad"
Write-Host ""
Write-Host "Next: git status, skim the diff, then commit and push."
