# Servidor HTTP estatico minimo para testar o site (PowerShell 5.1)
param(
    [string]$Root,
    [int]$Port = 8765
)
if (-not $Root) { $Root = Join-Path $PSScriptRoot "site" }
$ErrorActionPreference = "Stop"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()
Write-Host "Servindo $Root em http://127.0.0.1:$Port/"

$mimes = @{
    ".html"  = "text/html; charset=utf-8"
    ".css"   = "text/css; charset=utf-8"
    ".js"    = "text/javascript; charset=utf-8"
    ".json"  = "application/json; charset=utf-8"
    ".woff2" = "font/woff2"
    ".woff"  = "font/woff"
    ".svg"   = "image/svg+xml"
    ".png"   = "image/png"
    ".jpg"   = "image/jpeg"
    ".webp"  = "image/webp"
    ".ico"   = "image/x-icon"
    ".txt"   = "text/plain; charset=utf-8"
    ".md"    = "text/markdown; charset=utf-8"
}

while ($listener.IsListening) {
    try {
        $ctx = $listener.GetContext()
        $path = [System.Uri]::UnescapeDataString($ctx.Request.Url.LocalPath)
        if ($path -eq "/") { $path = "/index.html" }
        $rel = $path.TrimStart("/") -replace "/", [System.IO.Path]::DirectorySeparatorChar
        $file = Join-Path $Root $rel
        $full = [System.IO.Path]::GetFullPath($file)
        $raiz = [System.IO.Path]::GetFullPath($Root)
        if (-not $full.StartsWith($raiz, [System.StringComparison]::OrdinalIgnoreCase)) {
            $ctx.Response.StatusCode = 403
            $ctx.Response.Close()
            continue
        }
        if (Test-Path -LiteralPath $full -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($full)
            $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
            $ctx.Response.ContentType = if ($mimes.ContainsKey($ext)) { $mimes[$ext] } else { "application/octet-stream" }
            $ctx.Response.Headers.Add("Cache-Control", "no-store")
            $ctx.Response.ContentLength64 = $bytes.Length
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $ctx.Response.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("404 - $path")
            $ctx.Response.ContentType = "text/plain; charset=utf-8"
            $ctx.Response.ContentLength64 = $msg.Length
            $ctx.Response.OutputStream.Write($msg, 0, $msg.Length)
        }
        $ctx.Response.Close()
    } catch {
        Write-Host ("erro: " + $_.Exception.Message)
    }
}
