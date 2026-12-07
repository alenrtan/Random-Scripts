# switch params. i think not case sensitive.
param (
    [switch]$SkipDrivers,
    [switch]$SkipWindows,
    [switch]$SkipAutopilot,
    [switch]$AutopilotOnly
)

#inital welcome script
Write-Host "`nRunning DeployScript. Available Flags are -SkipDrivers | -SkipWindows | -SkipAutopilot | -AutopilotOnly`n" -ForegroundColor Cyan
Write-Host "If updates cause a restart, run this script again. Run until Autopilot Enrollment.`n"
Write-Host "Checking for connectivity..." -ForegroundColor Green
Start-Sleep -Seconds 8

# function decls
function Install-MissingDrivers {
    Write-Host "Checking for missing drivers..." -ForegroundColor Magenta
    Write-Host "You can skip this by using the -SkipDrivers flag`n" -ForegroundColor Yellow

    Try {
        if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
            Install-Module -Name PSWindowsUpdate -Force -AllowClobber
        }
        Import-Module PSWindowsUpdate

        $driverUpdates = Get-WindowsUpdate -MicrosoftUpdate -Category Drivers -AcceptAll -IgnoreReboot

        if ($driverUpdates) {
            Write-Host "Missing drivers found. Installing drivers..." -ForegroundColor Green
            Install-WindowsUpdate -MicrosoftUpdate -Category Drivers -AcceptAll -AutoReboot
            Write-Host "Missing drivers installed successfully, rebooting computer if needed." -ForegroundColor Green
            Start-Sleep -Seconds 10
        }
        else {
            Write-Host "No missing drivers found or all drivers are up to date. Now moving to Windows Updates..." -ForegroundColor Green
        }
    }
    catch {
        Write-Host "Error checking or installing drivers:`n$_`n" -ForegroundColor Red
    }
}

function Install-WindowsUpdates {
    Write-Host "Checking for Windows updates..." -ForegroundColor Magenta
    Write-Host "You can skip this by using the -SkipWindows flag`n" -ForegroundColor Yellow

    Try {
        if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
            Install-Module -Name PSWindowsUpdate -Force -AllowClobber
        }
        Import-Module PSWindowsUpdate

        $updates = Get-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot

        if ($updates) {
            Write-Host "Updates found. Installing updates..." -ForegroundColor Green
            Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -AutoReboot
            Write-Host "Windows updates installed successfully, rebooting computer if needed." -ForegroundColor Green
            Start-Sleep -Seconds 10
        }
        else {
            Write-Host "No updates found or the system is already up to date. Proceeding with AutoPilot enrollment" -ForegroundColor Green
        }
    }
    catch {
        Write-Host "Error checking or installing Windows updates: $_" -ForegroundColor Red
    }
}

# function for installing .NET 3.5 SP1 - needed for NW LERMS
function Install-DotNet35{
    Write-Host "Checking for .NET3.5..." -ForegroundColor Yellow

    try{
        $feature = Get-WindowsOptionalFeature -Online -FeatureName NetFx3

        if($feature.State -eq "Enabled"){
            Write-Host ".NET 3.5 SP 1 is already installed and enabled. Skipping..." -ForegroundColor GREEN
        }else{
            Write-Host ".NET 3.5 SP 1 is not found/enabled. Installing..." -ForegroundColor Magenta
            Enable-WindowsOptionalFeature -Online -FeatureName NetFx3 -All -NoRestart
            Write-Host "`n.NET 3.5 SP 1 has been installed successfully. Continuing..." -ForegroundColor GREEN
        }
    }catch{
        Write-Host "Error checking/installing .NET 3.5 SP 1: `n$_" -ForegroundColor Red
    }
}

function Add-Autopilot{
    Write-Host "Starting AutoPilot Enrollment. Admin Login required soon...`n" 
    Start-Sleep -seconds 3

    Set-ExecutionPolicy bypass
    Install-Script Get-WindowsAutoPilotInfo -Force
    Get-WindowsAutoPilotInfo -ONLINE -GroupTag ENROLL

    Write-Host "`n`nFinished enrolling. System will restart in 20 minutes.`n" -ForegroundColor Magenta
    shutdown -r -t 1200
}

# calling functions here
# basically main()

Try{
    if ((Test-Connection -ComputerName 1.1.1.1 -Count 1 -Quiet) -or (Test-Connection -ComputerName 8.8.8.8 -Count 1 -Quiet)){
        Write-Host "Connectivity is good. Proceeding with installer...`n`n" -ForegroundColor Green
        
        # check if autopilot is the only thing needed
        if ($AutopilotOnly){
            Add-Autopilot
            exit
        }

        # run the functions
        if (-not $SkipDrivers){
            Install-MissingDrivers
        }else{
            Write-Host "Skipping Driver Updates...`n"
        }

        #install 3.5 here!
        Install-DotNet35
        
        if (-not $SkipWindows){
            Install-WindowsUpdates
        }else{
            Write-Host "Skipping Windows Updates...`n"
        }

        if (-not $SkipAutopilot){
            Add-Autopilot
        }else{
            Write-Host "Skipping Autopilot Enrollment...`n"
        }
    }else{
        Write-Warning "No internet connection. Unable to ping 1.1.1.1 or 8.8.8.8. Check your connection."
        exit
    }
}catch{
    Write-Error "An unexpected warning occured: $_"
}
