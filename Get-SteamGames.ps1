<#
.SYNOPSIS
    Lists installed Steam games with their App IDs

.DESCRIPTION
    Scans Steam library folders and displays installed games with App IDs.
    Useful for finding the correct App ID for game launching scripts.

.PARAMETER Filter
    Filter games by name (case-insensitive partial match)

.PARAMETER ExportCSV
    Export results to CSV file

.EXAMPLE
    .\Get-SteamGames.ps1
    Lists all installed Steam games

.EXAMPLE
    .\Get-SteamGames.ps1 -Filter "call of duty"
    Find Call of Duty games

.EXAMPLE
    .\Get-SteamGames.ps1 -ExportCSV ".\steam_games.csv"
    Export game list to CSV
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$Filter = "",
    
    [Parameter(Mandatory=$false)]
    [string]$ExportCSV = ""
)

function Find-SteamPath {
    # Check common paths
    $paths = @(
        "${env:ProgramFiles(x86)}\Steam",
        "${env:ProgramFiles}\Steam",
        "C:\Program Files (x86)\Steam",
        "C:\Program Files\Steam"
    )
    
    foreach ($path in $paths) {
        if (Test-Path "$path\steam.exe") {
            return $path
        }
    }
    
    # Check registry
    try {
        $regPath = "HKCU:\Software\Valve\Steam"
        if (Test-Path $regPath) {
            $steamPath = (Get-ItemProperty -Path $regPath -Name "SteamPath" -ErrorAction SilentlyContinue).SteamPath
            if ($steamPath -and (Test-Path "$steamPath\steam.exe")) {
                return $steamPath
            }
        }
    } catch {
        # Ignore registry errors
    }
    
    return $null
}

function Get-SteamLibraryFolders {
    param([string]$SteamPath)
    
    $libraryFolders = @($SteamPath)
    $vdfPath = Join-Path $SteamPath "steamapps\libraryfolders.vdf"
    
    if (Test-Path $vdfPath) {
        $content = Get-Content $vdfPath -Raw
        
        # Parse library folders from VDF format
        $pathMatches = [regex]::Matches($content, '"path"\s+"([^"]+)"')
        foreach ($match in $pathMatches) {
            $path = $match.Groups[1].Value
            $path = $path -replace '\\\\', '\'
            if (Test-Path $path) {
                $libraryFolders += $path
            }
        }
    }
    
    return $libraryFolders | Select-Object -Unique
}

function Parse-AppManifest {
    param([string]$FilePath)
    
    try {
        $content = Get-Content $FilePath -Raw -ErrorAction Stop
        
        # Extract AppID
        $appIdMatch = [regex]::Match($content, '"appid"\s+"(\d+)"')
        $appId = if ($appIdMatch.Success) { $appIdMatch.Groups[1].Value } else { "Unknown" }
        
        # Extract Name
        $nameMatch = [regex]::Match($content, '"name"\s+"([^"]+)"')
        $name = if ($nameMatch.Success) { $nameMatch.Groups[1].Value } else { "Unknown" }
        
        # Extract Install Dir
        $installDirMatch = [regex]::Match($content, '"installdir"\s+"([^"]+)"')
        $installDir = if ($installDirMatch.Groups[1].Success) { $installDirMatch.Groups[1].Value } else { "" }
        
        # Extract Size
        $sizeMatch = [regex]::Match($content, '"SizeOnDisk"\s+"(\d+)"')
        $sizeBytes = if ($sizeMatch.Success) { [long]$sizeMatch.Groups[1].Value } else { 0 }
        $sizeGB = [math]::Round($sizeBytes / 1GB, 2)
        
        # Extract Last Updated
        $updateMatch = [regex]::Match($content, '"LastUpdated"\s+"(\d+)"')
        $lastUpdated = if ($updateMatch.Success) {
            try {
                $unixTime = [long]$updateMatch.Groups[1].Value
                [DateTimeOffset]::FromUnixTimeSeconds($unixTime).LocalDateTime.ToString("yyyy-MM-dd")
            } catch {
                "Unknown"
            }
        } else {
            "Unknown"
        }
        
        return [PSCustomObject]@{
            AppID = $appId
            Name = $name
            InstallDir = $installDir
            SizeGB = $sizeGB
            LastUpdated = $lastUpdated
            LibraryPath = Split-Path (Split-Path $FilePath -Parent) -Parent
        }
    } catch {
        Write-Warning "Failed to parse: $FilePath"
        return $null
    }
}

# Main script
Write-Host "`n╔════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║      Steam Game Library Scanner       ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════╝`n" -ForegroundColor Cyan

# Find Steam installation
$steamPath = Find-SteamPath

if (-not $steamPath) {
    Write-Host "❌ Steam installation not found!" -ForegroundColor Red
    Write-Host "Please ensure Steam is installed." -ForegroundColor Yellow
    exit 1
}

Write-Host "Steam Path: $steamPath" -ForegroundColor Green

# Find all library folders
Write-Host "Scanning Steam library folders..." -ForegroundColor Yellow
$libraryFolders = Get-SteamLibraryFolders -SteamPath $steamPath

Write-Host "Found $($libraryFolders.Count) library folder(s):" -ForegroundColor Cyan
foreach ($folder in $libraryFolders) {
    Write-Host "  - $folder" -ForegroundColor White
}

# Scan for installed games
Write-Host "`nScanning for installed games..." -ForegroundColor Yellow
$games = @()

foreach ($library in $libraryFolders) {
    $steamappsPath = Join-Path $library "steamapps"
    
    if (Test-Path $steamappsPath) {
        $manifests = Get-ChildItem -Path $steamappsPath -Filter "appmanifest_*.acf" -ErrorAction SilentlyContinue
        
        foreach ($manifest in $manifests) {
            $game = Parse-AppManifest -FilePath $manifest.FullName
            if ($game) {
                $games += $game
            }
        }
    }
}

# Apply filter if specified
if ($Filter) {
    $games = $games | Where-Object { $_.Name -like "*$Filter*" }
    Write-Host "`nFilter applied: '$Filter'" -ForegroundColor Cyan
}

# Sort by name
$games = $games | Sort-Object Name

# Display results
Write-Host "`n╔════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║          Installed Games               ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════╝`n" -ForegroundColor Green

if ($games.Count -eq 0) {
    Write-Host "No games found." -ForegroundColor Yellow
} else {
    Write-Host "Found $($games.Count) game(s):`n" -ForegroundColor White
    
    # Display in table format
    $games | Format-Table -Property @(
        @{Label="App ID"; Expression={$_.AppID}; Width=10},
        @{Label="Game Name"; Expression={$_.Name}; Width=50},
        @{Label="Size (GB)"; Expression={$_.SizeGB}; Width=10; Align="Right"},
        @{Label="Last Updated"; Expression={$_.LastUpdated}; Width=12}
    ) -AutoSize
    
    # Export to CSV if requested
    if ($ExportCSV) {
        $games | Export-Csv -Path $ExportCSV -NoTypeInformation -Encoding UTF8
        Write-Host "`n✓ Exported to: $ExportCSV" -ForegroundColor Green
    }
    
    # Show example usage
    Write-Host "`nExample Usage:" -ForegroundColor Cyan
    $firstGame = $games | Select-Object -First 1
    Write-Host ".\Launch-SteamGame.ps1 -AppID $($firstGame.AppID) -GameArgs `"-benchmark`"" -ForegroundColor Yellow
    
    # Show total size
    $totalSize = ($games | Measure-Object -Property SizeGB -Sum).Sum
    Write-Host "`nTotal installed size: $([math]::Round($totalSize, 2)) GB" -ForegroundColor Cyan
}

Write-Host ""

