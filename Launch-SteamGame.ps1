<#
.SYNOPSIS
    Steam Game Launcher for automated benchmark testing and game automation

.DESCRIPTION
    Launches Steam games with custom arguments for benchmark automation.
    Supports monitoring game process, timeout controls, and log capture.

.PARAMETER AppID
    Steam Application ID of the game to launch

.PARAMETER GameArgs
    Additional launch arguments to pass to the game

.PARAMETER WaitForExit
    Wait for the game process to exit before returning

.PARAMETER Timeout
    Maximum time in seconds to wait for game (0 = no timeout)

.PARAMETER LogPath
    Path to save launch logs and output

.PARAMETER KillAfterTimeout
    Kill the game process if timeout is reached

.EXAMPLE
    .\Launch-SteamGame.ps1 -AppID 730 -GameArgs "+exec benchmark.cfg"
    Launches CS:GO with benchmark configuration

.EXAMPLE
    .\Launch-SteamGame.ps1 -AppID 271590 -GameArgs "-benchmark" -WaitForExit -Timeout 300
    Launches GTA V with benchmark, waits up to 5 minutes

.EXAMPLE
    .\Launch-SteamGame.ps1 -AppID 1091500 -GameArgs "-benchmark -dx12" -LogPath ".\logs\cyberpunk_bench.log"
    Launches Cyberpunk 2077 benchmark with logging

.NOTES
    Author: Automation Script Collection
    Version: 1.0
#>

param(
    [Parameter(Mandatory=$true, HelpMessage="Steam App ID of the game")]
    [string]$AppID,
    
    [Parameter(Mandatory=$false, HelpMessage="Launch arguments for the game")]
    [string]$GameArgs = "",
    
    [Parameter(Mandatory=$false, HelpMessage="Wait for game to exit")]
    [switch]$WaitForExit,
    
    [Parameter(Mandatory=$false, HelpMessage="Timeout in seconds (0 = no timeout)")]
    [int]$Timeout = 0,
    
    [Parameter(Mandatory=$false, HelpMessage="Path to save logs")]
    [string]$LogPath = "",
    
    [Parameter(Mandatory=$false, HelpMessage="Kill process after timeout")]
    [switch]$KillAfterTimeout,
    
    [Parameter(Mandatory=$false, HelpMessage="Show detailed output")]
    [switch]$DetailedOutput
)

# Script configuration
$ErrorActionPreference = "Stop"
$script:SteamPath = ""
$script:GameProcess = $null

#region Helper Functions

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    
    switch ($Level) {
        "ERROR" { Write-Host $logMessage -ForegroundColor Red }
        "WARN"  { Write-Host $logMessage -ForegroundColor Yellow }
        "SUCCESS" { Write-Host $logMessage -ForegroundColor Green }
        default { Write-Host $logMessage }
    }
    
    if ($LogPath) {
        $logMessage | Out-File -FilePath $LogPath -Append -Encoding UTF8
    }
}

function Find-SteamPath {
    <#
    .SYNOPSIS
        Locates the Steam installation directory
    #>
    
    Write-Log "Searching for Steam installation..." "INFO"
    
    # Check common installation paths
    $commonPaths = @(
        "${env:ProgramFiles(x86)}\Steam",
        "${env:ProgramFiles}\Steam",
        "C:\Program Files (x86)\Steam",
        "C:\Program Files\Steam"
    )
    
    foreach ($path in $commonPaths) {
        if (Test-Path "$path\steam.exe") {
            Write-Log "Found Steam at: $path" "SUCCESS"
            return $path
        }
    }
    
    # Check registry
    try {
        $regPath = "HKCU:\Software\Valve\Steam"
        if (Test-Path $regPath) {
            $steamPath = (Get-ItemProperty -Path $regPath -Name "SteamPath").SteamPath
            if ($steamPath -and (Test-Path "$steamPath\steam.exe")) {
                Write-Log "Found Steam via registry: $steamPath" "SUCCESS"
                return $steamPath
            }
        }
    } catch {
        Write-Log "Registry check failed: $_" "WARN"
    }
    
    return $null
}

function Get-GameName {
    param([string]$AppID)
    
    <#
    .SYNOPSIS
        Attempts to get game name from Steam (basic lookup)
    #>
    
    # Common App IDs for reference (can be expanded)
    $knownGames = @{
        "730" = "Counter-Strike: Global Offensive"
        "271590" = "Grand Theft Auto V"
        "1091500" = "Cyberpunk 2077"
        "570" = "Dota 2"
        "292030" = "The Witcher 3"
        "1174180" = "Red Dead Redemption 2"
        "1145360" = "Halo Infinite"
        "1938090" = "Call of Duty: Black Ops 6"
        "2138710" = "Baldur's Gate 3"
    }
    
    if ($knownGames.ContainsKey($AppID)) {
        return $knownGames[$AppID]
    }
    
    return "App ID $AppID"
}

function Start-SteamGame {
    param(
        [string]$SteamPath,
        [string]$AppID,
        [string]$Args
    )
    
    <#
    .SYNOPSIS
        Launches the Steam game with specified arguments
    #>
    
    $gameName = Get-GameName -AppID $AppID
    Write-Log "Launching $gameName (App ID: $AppID)..." "INFO"
    
    # Build Steam URL with arguments
    $steamUrl = "steam://rungameid/$AppID"
    
    # If we have game arguments, we need to use a different approach
    if ($Args) {
        Write-Log "Launch arguments: $Args" "INFO"
        
        # Use steam.exe directly with arguments
        $steamExe = Join-Path $SteamPath "steam.exe"
        $fullArgs = "-applaunch $AppID $Args"
        
        Write-Log "Executing: $steamExe $fullArgs" "INFO"
        
        try {
            $process = Start-Process -FilePath $steamExe -ArgumentList $fullArgs -PassThru
            Start-Sleep -Seconds 2  # Give Steam time to process
            return $process
        } catch {
            Write-Log "Failed to launch game: $_" "ERROR"
            throw
        }
    } else {
        # Simple launch without arguments
        Write-Log "Executing: $steamUrl" "INFO"
        Start-Process $steamUrl
        Start-Sleep -Seconds 2
        return $null
    }
}

function Wait-ForGameProcess {
    param(
        [string]$AppID,
        [int]$TimeoutSeconds
    )
    
    <#
    .SYNOPSIS
        Waits for the game process to appear and optionally monitors it
    #>
    
    Write-Log "Waiting for game process to start..." "INFO"
    
    # Give Steam some time to launch the game
    $maxWait = 30
    $waited = 0
    $gameProcess = $null
    
    while ($waited -lt $maxWait) {
        Start-Sleep -Seconds 1
        $waited++
        
        # Try to find game process (this is tricky as we don't know the exact exe name)
        # We'll look for processes that started recently
        $recentProcesses = Get-Process | Where-Object { 
            $_.StartTime -gt (Get-Date).AddMinutes(-2) -and 
            $_.MainWindowTitle -ne "" 
        }
        
        if ($recentProcesses) {
            if ($DetailedOutput) {
                Write-Log "Found $($recentProcesses.Count) recent processes with windows" "INFO"
            }
            # Return the first one (might need refinement for specific games)
            $gameProcess = $recentProcesses | Select-Object -First 1
            break
        }
    }
    
    if ($gameProcess) {
        Write-Log "Game process detected: $($gameProcess.ProcessName) (PID: $($gameProcess.Id))" "SUCCESS"
        
        if ($WaitForExit) {
            Write-Log "Monitoring game process..." "INFO"
            
            if ($TimeoutSeconds -gt 0) {
                Write-Log "Timeout set to $TimeoutSeconds seconds" "INFO"
                $waited = $gameProcess.WaitForExit($TimeoutSeconds * 1000)
                
                if (-not $waited) {
                    Write-Log "Timeout reached after $TimeoutSeconds seconds" "WARN"
                    
                    if ($KillAfterTimeout) {
                        Write-Log "Killing game process..." "WARN"
                        Stop-Process -Id $gameProcess.Id -Force
                        Write-Log "Process terminated" "INFO"
                    }
                } else {
                    Write-Log "Game process exited normally" "SUCCESS"
                }
            } else {
                $gameProcess.WaitForExit()
                Write-Log "Game process exited" "SUCCESS"
            }
        }
        
        return $gameProcess
    } else {
        Write-Log "Could not detect game process (game may still be running)" "WARN"
        return $null
    }
}

function Show-GameLaunchInfo {
    param(
        [string]$AppID,
        [string]$Args
    )
    
    Write-Host "`n=== Steam Game Launcher ===" -ForegroundColor Cyan
    Write-Host "App ID: $AppID" -ForegroundColor White
    Write-Host "Game: $(Get-GameName -AppID $AppID)" -ForegroundColor White
    if ($Args) {
        Write-Host "Arguments: $Args" -ForegroundColor White
    }
    if ($Timeout -gt 0) {
        Write-Host "Timeout: $Timeout seconds" -ForegroundColor White
    }
    Write-Host "============================`n" -ForegroundColor Cyan
}

#endregion

#region Main Script

try {
    # Initialize log file
    if ($LogPath) {
        $logDir = Split-Path -Path $LogPath -Parent
        if ($logDir -and -not (Test-Path $logDir)) {
            New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        }
        Write-Log "=== Steam Game Launch Session Started ===" "INFO"
    }
    
    # Display launch information
    Show-GameLaunchInfo -AppID $AppID -Args $GameArgs
    
    # Find Steam installation
    $script:SteamPath = Find-SteamPath
    if (-not $script:SteamPath) {
        Write-Log "Steam installation not found! Please install Steam or check your installation." "ERROR"
        exit 1
    }
    
    # Check if Steam is running
    $steamProcess = Get-Process -Name "steam" -ErrorAction SilentlyContinue
    if (-not $steamProcess) {
        Write-Log "Steam is not running. Starting Steam..." "WARN"
        Start-Process -FilePath (Join-Path $script:SteamPath "steam.exe")
        Write-Log "Waiting for Steam to initialize..." "INFO"
        Start-Sleep -Seconds 10
    } else {
        Write-Log "Steam is already running" "SUCCESS"
    }
    
    # Launch the game
    $script:GameProcess = Start-SteamGame -SteamPath $script:SteamPath -AppID $AppID -Args $GameArgs
    
    # Wait and monitor if requested
    if ($WaitForExit) {
        $script:GameProcess = Wait-ForGameProcess -AppID $AppID -TimeoutSeconds $Timeout
    } else {
        Write-Log "Game launched. Script will not wait for exit." "SUCCESS"
    }
    
    Write-Log "=== Launch completed ===" "SUCCESS"
    
    if ($LogPath) {
        Write-Log "Log saved to: $LogPath" "INFO"
    }
    
    exit 0
    
} catch {
    Write-Log "Fatal error: $_" "ERROR"
    Write-Log $_.ScriptStackTrace "ERROR"
    exit 1
}

#endregion
