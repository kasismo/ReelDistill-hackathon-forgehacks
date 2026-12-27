$ErrorActionPreference = "Stop"
$Port = if ($env:PORT) { [int]$env:PORT } else { 8080 }
$Url = "http://localhost:$Port"

# 1. Locate Java >= 21
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    $candidates = @(
        "C:\Program Files\Java\jdk-25.0.4",
        "C:\Program Files\Eclipse Adoptium\jdk-21*",
        "C:\Program Files\Java\jdk-21*"
    )
    foreach ($pattern in $candidates) {
        $match = Get-Item $pattern -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($match) {
            $env:JAVA_HOME = $match.FullName
            $env:Path = "$env:JAVA_HOME\bin;$env:Path"
            break
        }
    }
}

if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    Write-Host "Error: Java 21+ is required but was not found." -ForegroundColor Red
    Write-Host "Install it with: winget install EclipseAdoptium.Temurin.21.JDK"
    exit 1
}

$javaVerOut = (& java -version 2>&1 | Out-String)
if ($javaVerOut -match 'version "(\d+)') {
    $major = [int]$matches[1]
    if ($major -lt 21) {
        Write-Host "Error: Java 21+ is required (detected Java $major)." -ForegroundColor Red
        Write-Host "Install it with: winget install EclipseAdoptium.Temurin.21.JDK"
        exit 1
    }
}

# 2. Check FFmpeg (optional)
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host "Warning: ffmpeg not found. Running safely with simulated keyframe filter stats." -ForegroundColor Yellow
    Write-Host "  Optional install: winget install Gyan.FFmpeg"
}

# 3. Check optional Phonon TTS sidecar (http://localhost:8880)
$PhononUrl = if ($env:PHONON_BASE_URL) { $env:PHONON_BASE_URL } else { "http://localhost:8880" }
try {
    $null = Invoke-RestMethod -Uri "$PhononUrl/health" -TimeoutSec 1 -ErrorAction Stop
    Write-Host "Phonon TTS sidecar detected at $PhononUrl (`$0.00 / Local TTS)." -ForegroundColor Green
} catch {
    Write-Host "Info: Phonon sidecar not running at $PhononUrl. Browser WASM / speechSynthesis fallback will be used." -ForegroundColor Yellow
    Write-Host "  Tip: Run 'docker compose up --build' for full catalog voices (phonon-31m-en q8)."
}

# 4. Check port availability
$portInUse = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($portInUse) {
    Write-Host "Error: Port $Port is already in use. Free it or set `$env:PORT=8081." -ForegroundColor Red
    exit 1
}

# 4. Open browser shortly after startup and launch Spring Boot headless
Start-Job -ScriptBlock {
    param($u)
    Start-Sleep -Seconds 5
    Start-Process $u
} -ArgumentList $Url | Out-Null

Write-Host "Starting Knowledge Consolidation Engine at $Url ..." -ForegroundColor Green
$env:SERVER_PORT = "$Port"
& .\mvnw.cmd spring-boot:run "-Dspring-boot.run.jvmArguments=-Djava.awt.headless=true"
