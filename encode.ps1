# Re-encode portfolio footage for the web.
# Sources stay untouched in _source, output goes to media/.
#   H.264 (HEVC and QuickTime do not play everywhere), 720px wide,
#   no audio track, faststart so playback can begin before the file is done.
#
# Frame rate matters here: the gameplay was captured at 60 and stays at 60,
# because smoothness is half of what the footage is meant to show. The
# marketing creatives are 30 at the source, so they stay 30.
# Sources are variable frame rate, so -r forces a constant rate and keeps
# the encoded duration equal to the original.

$ff  = "C:\Users\Alexander\AppData\Local\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-9.0-full_build\bin\ffmpeg.exe"
$root = "C:\MyProjects\jobs-research\portfolio"
$src  = Join-Path $root "_source"
$out  = Join-Path $root "media"

# source file -> output stem, fps, optional trim (start, duration in seconds)
$jobs = @(
  @{ In = "mjs.mp4";                 Out = "mjs";                Fps = 60 }
  @{ In = "5.mov";                   Out = "mjs-wave5";          Fps = 60 }
  @{ In = "10.mov";                  Out = "mjs-wave10";         Fps = 60 }
  @{ In = "mojo.mp4";                Out = "mojo";               Fps = 60 }
  @{ In = "jong.mp4";                Out = "jong";               Fps = 60 }
  @{ In = "spy.MP4";                 Out = "spy";                Fps = 60 }
  @{ In = "conveer select food.mp4"; Out = "cr-conveyor-food";   Fps = 30 }
  @{ In = "conveer-balls.mp4";       Out = "cr-conveyor-balls";  Fps = 30 }
  @{ In = "deca3 balls.mp4";         Out = "cr-deca3-balls";     Fps = 30 }
  @{ In = "deca3 food.mp4";          Out = "cr-deca3-food";      Fps = 30 }
)

$rows = @()
foreach ($j in $jobs) {
  $in = Join-Path $src $j.In
  if (-not (Test-Path $in)) { Write-Host "missing: $($j.In)"; continue }

  $mp4    = Join-Path $out "$($j.Out).mp4"
  $poster = Join-Path $out "$($j.Out).jpg"

  $args = @("-y", "-loglevel", "error")
  if ($j.Start) { $args += @("-ss", $j.Start) }
  $args += @("-i", $in)
  if ($j.Dur)   { $args += @("-t", $j.Dur) }
  $args += @(
    "-an", "-vf", "scale=720:-2", "-r", $j.Fps,
    "-c:v", "libx264", "-preset", "slow", "-crf", "26",
    "-profile:v", "main", "-pix_fmt", "yuv420p",
    "-movflags", "+faststart", $mp4
  )
  & $ff @args

  $posterAt = if ($j.Start) { [double]$j.Start + 1 } else { 1 }
  & $ff -y -loglevel error -ss $posterAt -i $in -frames:v 1 -vf "scale=480:-2" -q:v 4 $poster

  $rows += [pscustomobject]@{
    File = "$($j.Out).mp4"
    Fps  = $j.Fps
    MB   = [math]::Round((Get-Item $mp4).Length / 1MB, 1)
  }
}

$rows | Format-Table -AutoSize
"total: {0:N1} MB" -f (($rows | Measure-Object MB -Sum).Sum)
