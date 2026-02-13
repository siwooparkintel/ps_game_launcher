# PowerShell Script Collection

A collection of PowerShell and CMD scripts for command-line based automation, particularly focused on performance testing and benchmark automation.

## Scripts

### 1. Launch-SteamGame.ps1

A Steam game launcher for automated benchmark testing and game automation. Launches Steam games with custom arguments, monitors processes, and captures logs.

#### Features

- ✅ Launch Steam games by App ID
- ✅ Pass custom launch arguments for benchmarks
- ✅ Process monitoring and timeout controls
- ✅ Automatic log capture
- ✅ Steam installation auto-detection
- ✅ Wait for game exit or run in background

#### Basic Usage

```powershell
# Simple game launch
.\Launch-SteamGame.ps1 -AppID 730

# Launch with benchmark arguments
.\Launch-SteamGame.ps1 -AppID 730 -GameArgs "+exec benchmark.cfg"

# Launch with monitoring and timeout
.\Launch-SteamGame.ps1 -AppID 271590 -GameArgs "-benchmark" -WaitForExit -Timeout 300

# Full example with logging
.\Launch-SteamGame.ps1 -AppID 1091500 -GameArgs "-benchmark -dx12" `
    -WaitForExit -Timeout 600 -LogPath ".\logs\cyberpunk_bench.log" `
    -KillAfterTimeout
```

#### Common Steam App IDs

| App ID | Game Name |
|--------|-----------|
| 730 | Counter-Strike: Global Offensive |
| 271590 | Grand Theft Auto V |
| 1091500 | Cyberpunk 2077 |
| 570 | Dota 2 |
| 292030 | The Witcher 3 |
| 1174180 | Red Dead Redemption 2 |
| 1145360 | Halo Infinite |
| 2138710 | Baldur's Gate 3 |

#### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `AppID` | string | Yes | Steam Application ID of the game |
| `GameArgs` | string | No | Launch arguments to pass to the game |
| `WaitForExit` | switch | No | Wait for the game process to exit |
| `Timeout` | int | No | Maximum wait time in seconds (0 = no timeout) |
| `LogPath` | string | No | Path to save launch logs |
| `KillAfterTimeout` | switch | No | Kill the game process if timeout is reached |
| `Verbose` | switch | No | Enable verbose output |

#### Benchmark Automation Examples

**3DMark**
```powershell
.\Launch-SteamGame.ps1 -AppID 223850 -GameArgs "--auto" -WaitForExit -Timeout 900
```

**Shadow of the Tomb Raider**
```powershell
.\Launch-SteamGame.ps1 -AppID 750920 -GameArgs "-benchmark" -WaitForExit -Timeout 300 -LogPath ".\logs\sottr.log"
```

**Metro Exodus**
```powershell
.\Launch-SteamGame.ps1 -AppID 412020 -GameArgs "-benchmark" -WaitForExit -Timeout 600
```

**Far Cry 6**
```powershell
.\Launch-SteamGame.ps1 -AppID 2369390 -GameArgs "-benchmark" -WaitForExit -Timeout 300
```

#### Batch Benchmark Testing

Create a batch script to run multiple benchmarks:

```powershell
# benchmark-suite.ps1
$benchmarks = @(
    @{AppID="730"; Args="+exec benchmark.cfg"; Name="CSGO"},
    @{AppID="271590"; Args="-benchmark"; Name="GTA5"},
    @{AppID="1091500"; Args="-benchmark -dx12"; Name="Cyberpunk2077"}
)

foreach ($benchmark in $benchmarks) {
    Write-Host "`nRunning $($benchmark.Name) benchmark..." -ForegroundColor Cyan
    .\Launch-SteamGame.ps1 -AppID $benchmark.AppID -GameArgs $benchmark.Args `
        -WaitForExit -Timeout 600 `
        -LogPath ".\logs\$($benchmark.Name)_$(Get-Date -Format 'yyyyMMdd_HHmmss').log" `
        -KillAfterTimeout
    
    # Wait between benchmarks
    Start-Sleep -Seconds 30
}

Write-Host "`nAll benchmarks completed!" -ForegroundColor Green
```

#### Tips for Finding App IDs

1. **Use Get-SteamGames.ps1**: Run the included script to list all installed games
   ```powershell
   .\Get-SteamGames.ps1
   ```

2. **Steam Store URL**: The App ID is in the URL
   - Example: `https://store.steampowered.com/app/730/` → App ID is `730`

3. **SteamDB**: Visit [steamdb.info](https://steamdb.info) and search for your game

4. **Local Steam Library**: 
   ```powershell
   Get-ChildItem "C:\Program Files (x86)\Steam\steamapps\" -Filter "appmanifest_*.acf"
   ```

---

### 2. Get-SteamGames.ps1

Scans your Steam library and lists all installed games with their App IDs, sizes, and last update dates. Essential tool for finding the correct App ID for launching games.

#### Features

- ✅ Auto-detects Steam installation
- ✅ Scans all Steam library folders
- ✅ Shows App ID, name, size, and last update
- ✅ Filter games by name
- ✅ Export to CSV

#### Usage

```powershell
# List all installed games
.\Get-SteamGames.ps1

# Find specific games
.\Get-SteamGames.ps1 -Filter "call of duty"

# Export to CSV
.\Get-SteamGames.ps1 -ExportCSV ".\my_steam_games.csv"

# Find benchmark-capable games
.\Get-SteamGames.ps1 -Filter "tomb raider"
```

#### Example Output

```
╔════════════════════════════════════════╗
║      Steam Game Library Scanner       ║
╚════════════════════════════════════════╝

Steam Path: C:\Program Files (x86)\Steam
Found 2 library folder(s):
  - C:\Program Files (x86)\Steam
  - D:\SteamLibrary

Scanning for installed games...

╔════════════════════════════════════════╗
║          Installed Games               ║
╚════════════════════════════════════════╝

Found 45 game(s):

App ID     Game Name                                          Size (GB)  Last Updated
------     ---------                                          ---------  ------------
730        Counter-Strike: Global Offensive                        15.2  2026-02-10
271590     Grand Theft Auto V                                      94.5  2026-01-15
1091500    Cyberpunk 2077                                         102.3  2026-02-08
```

---

### 3. Run-BenchmarkSuite.ps1

Automated batch benchmark runner that executes multiple game benchmarks in sequence. Creates organized logs and generates summary reports.

#### Features

- ✅ Sequential benchmark execution
- ✅ Automatic logging for each benchmark
- ✅ Cool-down periods between tests
- ✅ Summary report generation
- ✅ Organized timestamped output folders
- ✅ Error handling and retry logic

#### Usage

```powershell
# Run benchmarks with default settings
.\Run-BenchmarkSuite.ps1

# Specify custom output directory
.\Run-BenchmarkSuite.ps1 -OutputDir "C:\BenchmarkResults"
```

#### Customizing Benchmark Suite

Edit the `$benchmarks` array in the script:

```powershell
$benchmarks = @(
    @{
        AppID = "730"
        Args = "+exec autoexec.cfg +timedemobench benchmark"
        Name = "CSGO"
        Timeout = 180
        Description = "Counter-Strike: Global Offensive"
    },
    # Add your own benchmarks here
    @{
        AppID = "YOUR_APP_ID"
        Args = "-your -benchmark -args"
        Name = "YourGameName"
        Timeout = 300
        Description = "Your Game Description"
    }
)
```

#### Output Structure

```
benchmark_results/
└── 20260213_143052/
    ├── CSGO.log
    ├── GTA5.log
    ├── Cyberpunk2077_DX12.log
    ├── Cyberpunk2077_Vulkan.log
    ├── ShadowOfTombRaider.log
    └── benchmark_summary.txt
```

---

## Quick Start Guide

### Step 1: Find Your Game's App ID

```powershell
.\Get-SteamGames.ps1 -Filter "your game name"
```

### Step 2: Launch a Single Benchmark

```powershell
.\Launch-SteamGame.ps1 -AppID 123456 -GameArgs "-benchmark" -WaitForExit -Timeout 300 -LogPath ".\test.log"
```

### Step 3: Run Automated Benchmark Suite

```powershell
.\Run-BenchmarkSuite.ps1
```

---

## Tips for Finding App IDs

1. **Use Get-SteamGames.ps1**: Run the included script to list all installed games
   ```powershell
   .\Get-SteamGames.ps1
   ```

2. **Steam Store URL**: The App ID is in the URL
   - Example: `https://store.steampowered.com/app/730/` → App ID is `730`

2. **SteamDB**: Visit [steamdb.info](https://steamdb.info) and search for your game

---

## Common Game Launch Arguments

### Benchmark Arguments

| Game | Arguments | Notes |
|------|-----------|-------|
| Shadow of the Tomb Raider | `-benchmark` | Built-in benchmark |
| Metro Exodus | `-benchmark` | Built-in benchmark |
| Far Cry 5/6 | `-benchmark` | Built-in benchmark |
| Cyberpunk 2077 | `-benchmark -dx12` or `-benchmark -vulkan` | Specify graphics API |
| Total War Series | `-benchmark` | Built-in benchmark |
| F1 Series | `-benchmark` | Built-in benchmark |

### Graphics API Selection

| Argument | Description |
|----------|-------------|
| `-dx11` | Force DirectX 11 |
| `-dx12` | Force DirectX 12 |
| `-vulkan` | Force Vulkan |
| `-opengl` | Force OpenGL |

### Common Debug/Performance Arguments

| Argument | Description |
|----------|-------------|
| `-fps` | Show FPS counter (game-dependent) |
| `-console` | Enable developer console |
| `-windowed` | Launch in windowed mode |
| `-fullscreen` | Force fullscreen |
| `-high` | High process priority |
| `-threads X` | Specify thread count |

---

## Troubleshooting

**Steam not found**
- Ensure Steam is installed in a standard location
- Check if the registry key exists: `HKCU:\Software\Valve\Steam`

**Game doesn't launch**
- Verify the App ID is correct
- Check if you own the game in your Steam library
- Make sure Steam is running and logged in

**Process monitoring doesn't work**
- Some games launch through a launcher, making process detection difficult
- Try without `-WaitForExit` for such games

**Timeout issues**
- Increase the `-Timeout` value for longer benchmarks
- Use `-Verbose` to see detailed progress

## Future Scripts

This collection will grow to include:
- Performance monitoring scripts
- FPS logging and analysis
- System resource monitoring
- Test result aggregation
- Report generation

## Contributing

When adding new scripts:
1. Use proper parameter documentation
2. Include examples in script help
3. Update this README with usage information
4. Follow PowerShell best practices

## License

Internal use for automation and testing purposes.
