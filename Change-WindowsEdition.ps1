# Windows 11 Enterprise to Pro Edition Changer
# Run this script as Administrator
# WARNING: Back up your system before running this script!

# Check if running as Administrator
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Please right-click PowerShell and select 'Run as administrator'" -ForegroundColor Yellow
    Exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Windows 11 Edition Changer" -ForegroundColor Cyan
Write-Host "Enterprise -> Pro" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Display current Windows edition
$currentEdition = (Get-WmiObject -Class Win32_OperatingSystem).Caption
Write-Host "Current Windows Edition: $currentEdition" -ForegroundColor Green
Write-Host ""

# Warning message
Write-Host "⚠️  WARNING:" -ForegroundColor Yellow
Write-Host "- This will change your Windows edition to Pro" -ForegroundColor Yellow
Write-Host "- Your system will be restarted after the change" -ForegroundColor Yellow
Write-Host "- Ensure you have backed up important files" -ForegroundColor Yellow
Write-Host "- This process cannot be easily reversed without reinstalling" -ForegroundColor Yellow
Write-Host ""

# Confirm user wants to proceed
$confirm = Read-Host "Do you want to proceed? (Type 'yes' to continue)"
if ($confirm -ne "yes") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    Exit 0
}

Write-Host ""
Write-Host "Starting Windows edition change..." -ForegroundColor Cyan
Write-Host ""

# Change edition to Pro using GVLK key
# GVLK (Generic Volume License Key) for Windows 11 Pro
$proGVLK = "W269N-WFGWX-YVC9B-4J6C9-T83GV"

try {
    Write-Host "Step 1: Setting Product Key to Windows 11 Pro GVLK..." -ForegroundColor Cyan
    $licenseService = Get-WmiObject -Query 'select * from SoftwareLicensingService'
    $licenseService.InstallProductKey($proGVLK) | Out-Null
    Write-Host "✓ Product key set successfully" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "Step 2: Refreshing license status..." -ForegroundColor Cyan
    $licenseService.RefreshLicenseStatus() | Out-Null
    Write-Host "✓ License status refreshed" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "Step 3: Changing Windows edition..." -ForegroundColor Cyan
    # Use cscript to run the slmgr.vbs script
    cscript.exe C:\Windows\System32\slmgr.vbs /ckms | Out-Null
    cscript.exe C:\Windows\System32\slmgr.vbs /upk | Out-Null
    cscript.exe C:\Windows\System32\slmgr.vbs /ipk $proGVLK | Out-Null
    cscript.exe C:\Windows\System32\slmgr.vbs /skms kms.digiboy.ir | Out-Null
    cscript.exe C:\Windows\System32\slmgr.vbs /ato | Out-Null
    
    Write-Host "✓ Edition change initiated" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Edition change process completed!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your system will restart in 60 seconds..." -ForegroundColor Yellow
    Write-Host "Press Ctrl+C to cancel the restart if needed" -ForegroundColor Yellow
    Write-Host ""
    
    # Wait 60 seconds before restart
    Start-Sleep -Seconds 60
    
    # Restart the system
    Write-Host "Restarting system now..." -ForegroundColor Cyan
    Restart-Computer -Force
    
} catch {
    Write-Host "ERROR: An error occurred during the process" -ForegroundColor Red
    Write-Host "Error details: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting steps:" -ForegroundColor Yellow
    Write-Host "1. Ensure you are running as Administrator" -ForegroundColor Yellow
    Write-Host "2. Check your internet connection (KMS activation requires it)" -ForegroundColor Yellow
    Write-Host "3. Try running the script again" -ForegroundColor Yellow
    Write-Host "4. Consider using the GitHub tool: TheMMC/In-Place_Upgrade_Helper" -ForegroundColor Yellow
    Exit 1
}
