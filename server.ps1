$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$url = 'http://localhost:8000/'
$types = @{ 'index.html'='text/html; charset=utf-8'; 'sw.js'='text/javascript'; 'offline-bot.js'='text/javascript'; 'manifest.webmanifest'='application/manifest+json'; 'apple-touch-icon.png'='image/png' }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
try { $listener.Start() } catch { Write-Host "Cannot start. It may already be running: $url"; Start-Process $url; Read-Host 'Press Enter'; exit }
Write-Host "Running at $url  -  keep this window open."
Start-Process $url
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $name = $ctx.Request.Url.AbsolutePath.TrimStart('/')
    if ($name -eq '') { $name = 'index.html' }
    $path = Join-Path $root $name
    if ($types.ContainsKey($name) -and (Test-Path $path)) {
      $bytes = [System.IO.File]::ReadAllBytes($path)
      $ctx.Response.ContentType = $types[$name]
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else { $ctx.Response.StatusCode = 404 }
  } catch { } finally { try { $ctx.Response.Close() } catch { } }
}
