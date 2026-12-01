# Windows: renders all loaders and builds doc/loaders.gif
# Needs: Flutter and ffmpeg in PATH  (winget install Gyan.FFmpeg)
#
#   powershell -ExecutionPolicy Bypass -File tool/make_gif.ps1
#   powershell -ExecutionPolicy Bypass -File tool/make_gif.ps1 -Fps 15 -Seconds 6 -Cols 10
param(
  [int]$Fps = 20,
  [int]$Seconds = 4,
  [int]$Cols = 12,
  [int]$Tile = 100,
  [int]$Scale = 1,
  [string]$Frames = "build/gif_frames",
  [string]$Out = "doc/loaders.gif",
  [switch]$SkipRender   # reuse the PNG frames already in $Frames
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
  Write-Host "ffmpeg not found. Install it with:  winget install Gyan.FFmpeg" -ForegroundColor Yellow
  Write-Host "Then CLOSE and reopen the terminal and run this script again with -SkipRender (frames are kept)." -ForegroundColor Yellow
  exit 1
}

if (-not $SkipRender) {
  flutter test tool/export_gif_test.dart `
    --dart-define=FPS=$Fps --dart-define=SECONDS=$Seconds --dart-define=COLS=$Cols `
    --dart-define=TILE=$Tile --dart-define=SCALE=$Scale --dart-define=OUT=$Frames
}

New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null
ffmpeg -y -framerate $Fps -i "$Frames/frame_%04d.png" -vf "palettegen=stats_mode=diff" "$Frames/palette.png"
ffmpeg -y -framerate $Fps -i "$Frames/frame_%04d.png" -i "$Frames/palette.png" `
  -lavfi "paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" -loop 0 $Out
Write-Host "Done: $Out"
