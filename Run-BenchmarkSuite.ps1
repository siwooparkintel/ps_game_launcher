<#
.SYNOPSIS
    Example batch benchmark runner using the Steam Game Launcher

.DESCRIPTION
    Demonstrates how to automate multiple game benchmarks in sequence.
    Creates logs and summary reports for each benchmark run.

.PARAMETER OutputDir
    Directory to store benchmark logs (default: .\benchmark_results)

.EXAMPLE
    .\Run-BenchmarkSuite.ps1
    Run all benchmarks with default settings

.EXAMPLE
    .\Run-BenchmarkSuite.ps1 -OutputDir "C:\BenchmarkResults"
    Run benchmarks with custom output directory
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = ".\benchmark_results"
)

# Configuration
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$sessionDir = Join-Path $OutputDir $timestamp

# Create output directory
if (-not (Test-Path $sessionDir)) {
    New-Item -Path $sessionDir -ItemType Directory -Force | Out-Null
}

Write-Host "`nΓòöΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòù" -ForegroundColor Cyan
Write-Host "Γòæ   Automated Benchmark Suite Runner    Γòæ" -ForegroundColor Cyan
Write-Host "ΓòÜΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓò¥`n" -ForegroundColor Cyan

# Define benchmark configurations
$benchmarks = @(
    @{
        AppID = "730"
        Args = "+exec autoexec.cfg +timedemobench benchmark"
        Name = "CSGO"
        Timeout = 180
        Description = "Counter-Strike: Global Offensive"
    },
    @{
        AppID = "271590"
        Args = "-benchmark"
        Name = "GTA5"
        Timeout = 300
        Description = "Grand Theft Auto V"
    },
    @{
        AppID = "1091500"
        Args = "-benchmark -dx12"
        Name = "Cyberpunk2077_DX12"
        Timeout = 600
        Description = "Cyberpunk 2077 (DirectX 12)"
    },
    @{
        AppID = "1091500"
        Args = "-benchmark -vulkan"
        Name = "Cyberpunk2077_Vulkan"
        Timeout = 600
        Description = "Cyberpunk 2077 (Vulkan)"
    },
    @{
        AppID = "750920"
        Args = "-benchmark"
        Name = "ShadowOfTombRaider"
        Timeout = 300
        Description = "Shadow of the Tomb Raider"
    }
)

# Summary results
$results = @()

Write-Host "Session Directory: $sessionDir`n" -ForegroundColor Yellow
Write-Host "Total Benchmarks: $($benchmarks.Count)`n" -ForegroundColor White

# Run each benchmark
for ($i = 0; $i -lt $benchmarks.Count; $i++) {
    $bench = $benchmarks[$i]
    $benchNum = $i + 1
    
    Write-Host "ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ" -ForegroundColor DarkGray
    Write-Host "Benchmark $benchNum of $($benchmarks.Count): $($bench.Description)" -ForegroundColor Green
    Write-Host "ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ" -ForegroundColor DarkGray
    
    $logPath = Join-Path $sessionDir "$($bench.Name).log"
    $startTime = Get-Date
    
    try {
        # Launch the benchmark
        $launcherPath = Join-Path $PSScriptRoot "Launch-SteamGame.ps1"
        
        & $launcherPath `
            -AppID $bench.AppID `
            -GameArgs $bench.Args `
            -WaitForExit `
            -Timeout $bench.Timeout `
            -LogPath $logPath `
            -KillAfterTimeout
        
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        
        $result = @{
            Name = $bench.Name
            Description = $bench.Description
            Status = "Completed"
            Duration = [math]::Round($duration, 2)
            LogFile = $logPath
            StartTime = $startTime
            EndTime = $endTime
        }
        
        Write-Host "`nΓ£ô Benchmark completed in $([math]::Round($duration, 1)) seconds`n" -ForegroundColor Green
        
    } catch {
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        
        $result = @{
            Name = $bench.Name
            Description = $bench.Description
            Status = "Failed"
            Duration = [math]::Round($duration, 2)
            LogFile = $logPath
            Error = $_.Exception.Message
            StartTime = $startTime
            EndTime = $endTime
        }
        
        Write-Host "`nΓ£ù Benchmark failed: $($_.Exception.Message)`n" -ForegroundColor Red
    }
    
    $results += [PSCustomObject]$result
    
    # Wait between benchmarks to allow system to cool down
    if ($benchNum -lt $benchmarks.Count) {
        Write-Host "Waiting 60 seconds before next benchmark..." -ForegroundColor Yellow
        Start-Sleep -Seconds 60
    }
}

# Generate summary report
Write-Host "`nΓòöΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòù" -ForegroundColor Cyan
Write-Host "Γòæ          Benchmark Summary             Γòæ" -ForegroundColor Cyan
Write-Host "ΓòÜΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓòÉΓò¥`n" -ForegroundColor Cyan

$results | Format-Table -Property Name, Status, Duration -AutoSize

# Save detailed summary
$summaryPath = Join-Path $sessionDir "benchmark_summary.txt"
$summaryContent = @"
Automated Benchmark Suite - Summary Report
==========================================
Session: $timestamp
Total Benchmarks: $($benchmarks.Count)
Completed: $($results.Where({$_.Status -eq 'Completed'}).Count)
Failed: $($results.Where({$_.Status -eq 'Failed'}).Count)

Detailed Results:
"@

foreach ($result in $results) {
    $summaryContent += @"

----------------------------------------
Benchmark: $($result.Description)
Status: $($result.Status)
Duration: $($result.Duration) seconds
Start Time: $($result.StartTime)
End Time: $($result.EndTime)
Log File: $($result.LogFile)
"@
    if ($result.Error) {
        $summaryContent += "`nError: $($result.Error)"
    }
}

$summaryContent | Out-File -FilePath $summaryPath -Encoding UTF8

Write-Host "`nDetailed summary saved to:" -ForegroundColor Yellow
Write-Host $summaryPath -ForegroundColor White

# Calculate total time
$totalDuration = ($results | Measure-Object -Property Duration -Sum).Sum
Write-Host "`nTotal execution time: $([math]::Round($totalDuration / 60, 1)) minutes" -ForegroundColor Cyan

# Check for failures
$failures = $results.Where({$_.Status -eq 'Failed'})
if ($failures.Count -gt 0) {
    Write-Host "`nΓÜá Warning: $($failures.Count) benchmark(s) failed" -ForegroundColor Red
    exit 1
} else {
    Write-Host "`nΓ£ô All benchmarks completed successfully!" -ForegroundColor Green
    exit 0
}
