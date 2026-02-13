# Quick Start Guide - Steam Game Launcher

Get up and running with automated Steam game benchmarks in 5 minutes.

## Prerequisites

- Windows PC with PowerShell 5.1 or later
- Steam installed and logged in
- Games installed that you want to benchmark

## Step 1: Find Your Games (30 seconds)

Open PowerShell in this directory and run:

```powershell
.\Get-SteamGames.ps1
```

This will show all your installed Steam games with their App IDs. Example output:

```
App ID     Game Name                          Size (GB)  Last Updated
------     ---------                          ---------  ------------
730        Counter-Strike: Global Offensive        15.2  2026-02-10
1091500    Cyberpunk 2077                         102.3  2026-02-08
750920     Shadow of the Tomb Raider               45.6  2026-01-20
```

**Note the App ID** of the game you want to benchmark.

## Step 2: Launch Your First Benchmark (1 minute)

### Option A: Simple Launch (No Logging)

```powershell
.\Launch-SteamGame.ps1 -AppID 750920 -GameArgs "-benchmark"
```

This launches Shadow of the Tomb Raider's benchmark and returns immediately.

### Option B: With Monitoring and Logging

```powershell
.\Launch-SteamGame.ps1 -AppID 750920 -GameArgs "-benchmark" `
    -WaitForExit -Timeout 300 -LogPath ".\my_first_benchmark.log"
```

This will:
- Launch the benchmark
- Wait for it to complete (max 5 minutes)
- Save a log file
- Report when finished

## Step 3: Run a Benchmark Suite (2 minutes)

### Quick Test Suite

Create a file called `my-quick-test.ps1`:

```powershell
# Quick 3-game benchmark suite
$tests = @(
    @{AppID="730"; Args="+benchmark"; Name="CSGO"; Timeout=120},
    @{AppID="750920"; Args="-benchmark"; Name="TombRaider"; Timeout=180},
    @{AppID="1091500"; Args="-benchmark -dx12"; Name="Cyberpunk"; Timeout=300}
)

foreach ($test in $tests) {
    Write-Host "`nRunning $($test.Name)..." -ForegroundColor Cyan
    .\Launch-SteamGame.ps1 -AppID $test.AppID -GameArgs $test.Args `
        -WaitForExit -Timeout $test.Timeout `
        -LogPath ".\logs\$($test.Name).log" -KillAfterTimeout
    
    Start-Sleep -Seconds 30  # Cool down
}
```

Run it:

```powershell
.\my-quick-test.ps1
```

### Or Use the Pre-Made Suite

```powershell
.\Run-BenchmarkSuite.ps1
```

Edit [Run-BenchmarkSuite.ps1](Run-BenchmarkSuite.ps1) to add your own games.

## Common Use Cases

### Use Case 1: Test Different Graphics APIs

```powershell
# Test Cyberpunk 2077 with DX12 and Vulkan
.\Launch-SteamGame.ps1 -AppID 1091500 -GameArgs "-benchmark -dx12" `
    -WaitForExit -Timeout 600 -LogPath ".\logs\cp77_dx12.log"

Start-Sleep -Seconds 60  # Cool down

.\Launch-SteamGame.ps1 -AppID 1091500 -GameArgs "-benchmark -vulkan" `
    -WaitForExit -Timeout 600 -LogPath ".\logs\cp77_vulkan.log"
```

### Use Case 2: Overnight Benchmark Marathon

```powershell
# Run comprehensive benchmarks while you sleep
.\Run-BenchmarkSuite.ps1 -OutputDir "C:\BenchmarkResults\overnight_$(Get-Date -Format 'yyyyMMdd')"
```

### Use Case 3: Find Performance Bottlenecks

```powershell
# Test at different thread counts
$threadCounts = @(4, 8, 16)
foreach ($threads in $threadCounts) {
    .\Launch-SteamGame.ps1 -AppID 730 -GameArgs "+benchmark -threads $threads" `
        -WaitForExit -Timeout 180 -LogPath ".\logs\csgo_${threads}threads.log"
}
```

### Use Case 4: Quick FPS Test

```powershell
# Launch game and manually play for FPS testing
.\Launch-SteamGame.ps1 -AppID 730 -GameArgs "+fps_max 0 -console"
```

## Understanding the Parameters

| Parameter | What It Does | When To Use |
|-----------|--------------|-------------|
| `-AppID` | Steam App ID of the game | Always (required) |
| `-GameArgs` | Arguments passed to game | When you need benchmark mode or special settings |
| `-WaitForExit` | Script waits for game to close | When you want automated testing |
| `-Timeout` | Max time to wait (seconds) | With `-WaitForExit` to prevent hanging |
| `-LogPath` | Save output to file | When you want to keep records |
| `-KillAfterTimeout` | Force close after timeout | With `-Timeout` for automation |
| `-Verbose` | Show detailed messages | When troubleshooting |

## Tips for Success

### ✅ DO:
- Test with one game first before batch processing
- Use reasonable timeout values (benchmark time + 60 seconds)
- Monitor system temperature during intensive benchmarks
- Close background applications for consistent results
- Use descriptive log file names with dates

### ❌ DON'T:
- Run benchmarks on battery power (laptops)
- Chain too many benchmarks without cool-down periods
- Use very short timeouts (benchmark might not finish)
- Forget to check if game is fully updated
- Run other intensive tasks during benchmarks

## Troubleshooting

### "Steam installation not found"
```powershell
# Check if Steam is running
Get-Process steam

# If not, start Steam manually first
```

### "Game doesn't launch"
```powershell
# Verify the App ID
.\Get-SteamGames.ps1 -Filter "game name"

# Test without arguments first
.\Launch-SteamGame.ps1 -AppID YOUR_APP_ID
```

### "Benchmark never completes"
- Increase the `-Timeout` value
- Some games require manual interaction (press Start, etc.)
- Check if the game has a separate benchmark tool

### "Process detection failed"
- This is normal for some games
- The script still works, just can't monitor the process
- Don't use `-WaitForExit` for such games

## Next Steps

1. **Customize Your Suite**: Edit [Run-BenchmarkSuite.ps1](Run-BenchmarkSuite.ps1) with your games

2. **Check Configuration Template**: See [benchmark-config-template.ps1](benchmark-config-template.ps1) for advanced configs

3. **Integrate with Analysis Tools**: Parse log files with your FPS analysis scripts

4. **Automate with Task Scheduler**: Run benchmarks on a schedule
   ```powershell
   # Create a scheduled task
   $action = New-ScheduledTaskAction -Execute "PowerShell.exe" `
       -Argument "-File C:\path\to\Run-BenchmarkSuite.ps1"
   $trigger = New-ScheduledTaskTrigger -Daily -At 2am
   Register-ScheduledTask -TaskName "NightlyBenchmarks" -Action $action -Trigger $trigger
   ```

## Examples Library

### Gaming PC Testing
```powershell
# Test popular AAA titles
$aaa_games = @("1091500", "271590", "1174180", "750920", "292030")
foreach ($game in $aaa_games) {
    .\Launch-SteamGame.ps1 -AppID $game -GameArgs "-benchmark" `
        -WaitForExit -Timeout 600 -LogPath ".\logs\game_$game.log" -KillAfterTimeout
    Start-Sleep 120
}
```

### Competitive FPS Testing
```powershell
# Test eSports titles
.\Launch-SteamGame.ps1 -AppID 730 -GameArgs "+fps_max 300 -tickrate 128" `
    -LogPath ".\logs\csgo_competitive.log"
```

### Driver Update Validation
```powershell
# Before driver update
.\Run-BenchmarkSuite.ps1 -OutputDir ".\results\before_driver_update"

# After driver update
.\Run-BenchmarkSuite.ps1 -OutputDir ".\results\after_driver_update"

# Compare results from both folders
```

## Getting Help

- Check the [README.md](README.md) for detailed documentation
- Review [benchmark-config-template.ps1](benchmark-config-template.ps1) for configuration examples
- Use `-Verbose` flag for detailed output
- Check log files for error messages

## Ready to Go! 🚀

You're all set! Start with a simple test:

```powershell
# Find your game
.\Get-SteamGames.ps1 -Filter "your game"

# Run a quick test
.\Launch-SteamGame.ps1 -AppID YOUR_APP_ID -GameArgs "-benchmark" -WaitForExit -Timeout 300
```

Happy benchmarking!
