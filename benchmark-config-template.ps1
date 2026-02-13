# Steam Game Launcher - Configuration Template
# Copy this file and customize for your benchmark needs

# ===========================================
# BENCHMARK CONFIGURATION TEMPLATE
# ===========================================

# Example 1: Single Game Benchmark
# Purpose: Run a single benchmark with logging
$config1 = @{
    AppID = "1091500"                          # Cyberpunk 2077
    GameArgs = "-benchmark -dx12"              # DX12 benchmark
    WaitForExit = $true
    Timeout = 600                              # 10 minutes
    LogPath = ".\logs\cyberpunk_bench.log"
    KillAfterTimeout = $true
}

# Example 2: Quick Test (No Wait)
# Purpose: Launch game and return immediately
$config2 = @{
    AppID = "730"                              # CS:GO
    GameArgs = "+exec benchmark.cfg"
    WaitForExit = $false
}

# Example 3: Long Running Benchmark
# Purpose: Extended benchmark with no timeout
$config3 = @{
    AppID = "271590"                           # GTA V
    GameArgs = "-benchmark"
    WaitForExit = $true
    Timeout = 0                                # No timeout
    LogPath = ".\logs\gta5_full_bench.log"
}

# ===========================================
# BENCHMARK SUITE CONFIGURATION
# ===========================================

# Full benchmark suite - customize this array
$BenchmarkSuite = @(
    # Competitive FPS Games
    @{
        AppID = "730"
        Args = "+exec autoexec.cfg +timedemobench benchmark"
        Name = "CSGO_Competitive"
        Timeout = 180
        Description = "Counter-Strike: Global Offensive - Competitive Settings"
    },
    
    @{
        AppID = "1172470"
        Args = "-benchmark"
        Name = "ApexLegends"
        Timeout = 240
        Description = "Apex Legends Benchmark"
    },
    
    # AAA Open World Games
    @{
        AppID = "271590"
        Args = "-benchmark"
        Name = "GTA5"
        Timeout = 300
        Description = "Grand Theft Auto V"
    },
    
    @{
        AppID = "1174180"
        Args = "-benchmark"
        Name = "RDR2"
        Timeout = 360
        Description = "Red Dead Redemption 2"
    },
    
    # Ray Tracing Benchmarks
    @{
        AppID = "1091500"
        Args = "-benchmark -dx12"
        Name = "Cyberpunk2077_DX12_RT"
        Timeout = 600
        Description = "Cyberpunk 2077 - DirectX 12 with Ray Tracing"
    },
    
    @{
        AppID = "292030"
        Args = "-benchmark"
        Name = "Witcher3"
        Timeout = 300
        Description = "The Witcher 3: Wild Hunt"
    },
    
    # Standard Benchmarks
    @{
        AppID = "750920"
        Args = "-benchmark"
        Name = "ShadowTombRaider"
        Timeout = 300
        Description = "Shadow of the Tomb Raider"
    },
    
    @{
        AppID = "412020"
        Args = "-benchmark"
        Name = "MetroExodus"
        Timeout = 400
        Description = "Metro Exodus Enhanced Edition"
    },
    
    # Vulkan API Tests
    @{
        AppID = "1091500"
        Args = "-benchmark -vulkan"
        Name = "Cyberpunk2077_Vulkan"
        Timeout = 600
        Description = "Cyberpunk 2077 - Vulkan API"
    },
    
    @{
        AppID = "883710"
        Args = "-benchmark"
        Name = "Doom_Vulkan"
        Timeout = 240
        Description = "DOOM (Vulkan)"
    }
)

# ===========================================
# COMMON GAME APP IDs
# ===========================================

$CommonAppIDs = @{
    # FPS/Competitive
    "CSGO" = "730"
    "Valorant" = "" # Riot Games launcher, not Steam
    "Apex" = "1172470"
    "Overwatch2" = "" # Battle.net, not Steam
    "Rainbow6" = "359550"
    "CallOfDutyMW2" = "1938090"
    
    # AAA Single Player
    "Cyberpunk" = "1091500"
    "GTA5" = "271590"
    "RDR2" = "1174180"
    "Witcher3" = "292030"
    "AssassinsCreedValhalla" = "2208920"
    "HorizonZeroDawn" = "1151640"
    
    # Benchmark Standards
    "ShadowTombRaider" = "750920"
    "MetroExodus" = "412020"
    "FarCry6" = "2369390"
    "TotalWarWarhammer3" = "1142710"
    "F12021" = "1134570"
    
    # Ray Tracing Showcases
    "ControlUltimate" = "870780"
    "MinecraftRTX" = "1520010"
    "PortalRTX" = "2012840"
    
    # Strategy/RPG
    "BaldursGate3" = "2138710"
    "EldenRing" = "1245620"
    "DiabloIV" = "" # Battle.net
    "StarfieldA" = "" # Microsoft Store/Game Pass
}

# ===========================================
# COMMON LAUNCH ARGUMENTS
# ===========================================

$CommonArgs = @{
    # Graphics API
    "DX11" = "-dx11"
    "DX12" = "-dx12"
    "Vulkan" = "-vulkan"
    "OpenGL" = "-opengl"
    
    # Benchmark
    "Benchmark" = "-benchmark"
    "AutoBench" = "-autobench"
    
    # Display
    "Fullscreen" = "-fullscreen"
    "Windowed" = "-windowed"
    "Borderless" = "-borderless"
    
    # Performance
    "HighPriority" = "-high"
    "LowPriority" = "-low"
    "NoVSync" = "-novsync"
    "FPSCounter" = "-fps"
    
    # Debug
    "Console" = "-console"
    "DevMode" = "-dev"
    "Verbose" = "-verbose"
    
    # Threading
    "SingleThread" = "-threads 1"
    "QuadCore" = "-threads 4"
    "OctoCore" = "-threads 8"
}

# ===========================================
# USAGE EXAMPLES
# ===========================================

<#

# Example 1: Run single benchmark
.\Launch-SteamGame.ps1 @config1

# Example 2: Run with custom config
$myConfig = @{
    AppID = $CommonAppIDs["Cyberpunk"]
    GameArgs = "$($CommonArgs.Benchmark) $($CommonArgs.DX12)"
    WaitForExit = $true
    Timeout = 600
    LogPath = ".\benchmark_results\$(Get-Date -Format 'yyyyMMdd_HHmmss')_cyberpunk.log"
}
.\Launch-SteamGame.ps1 @myConfig

# Example 3: Run benchmark suite
.\Run-BenchmarkSuite.ps1 -OutputDir ".\results\$(Get-Date -Format 'yyyyMMdd')"

# Example 4: Test specific game with timeout
.\Launch-SteamGame.ps1 -AppID $CommonAppIDs["MetroExodus"] `
    -GameArgs $CommonArgs.Benchmark `
    -WaitForExit -Timeout 300 `
    -KillAfterTimeout

# Example 5: Run multiple API tests
$apis = @("DX11", "DX12", "Vulkan")
foreach ($api in $apis) {
    $appId = $CommonAppIDs["Cyberpunk"]
    $args = "$($CommonArgs.Benchmark) $($CommonArgs[$api])"
    $logName = ".\logs\cyberpunk_$api.log"
    
    Write-Host "Testing $api..." -ForegroundColor Cyan
    .\Launch-SteamGame.ps1 -AppID $appId -GameArgs $args `
        -WaitForExit -Timeout 600 -LogPath $logName -KillAfterTimeout
    
    Start-Sleep -Seconds 60  # Cool down between tests
}

#>

# ===========================================
# NOTES AND TIPS
# ===========================================

<#

1. Always test with a single game first before running batch benchmarks

2. Monitor system temperature during benchmarks - use appropriate cool-down periods

3. Close background applications for consistent results

4. Some games require specific launch arguments - check game documentation

5. Use Get-SteamGames.ps1 to find App IDs for installed games

6. Log files can be parsed for FPS data and performance metrics

7. Timeout values should account for loading times + benchmark duration

8. Some games may require Steam to be in Big Picture mode

9. Verify game is fully updated before benchmark testing

10. Consider using different quality presets for comprehensive testing

#>
