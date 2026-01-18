$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:3000/")
$listener.Start()
Write-Host "Server started on http://localhost:3000"

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    
    $path = if ($request.Url.LocalPath -eq "/" -or $request.Url.LocalPath -eq "") { "camisa.html" } else { $request.Url.LocalPath.TrimStart("/") }
    $fullPath = Join-Path (Get-Location) $path
    
    if (Test-Path $fullPath) {
        $bytes = [System.IO.File]::ReadAllBytes($fullPath)
        
        $contentType = switch -Regex ($fullPath) {
            "\.html$" { "text/html" }
            "\.css$" { "text/css" }
            "\.js$" { "text/javascript" }
            "\.json$" { "application/json" }
            "\.png$|\.jpg$|\.jpeg$|\.gif$" { "image/*" }
            default { "application/octet-stream" }
        }
        
        $response.ContentType = $contentType
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
        $response.StatusCode = 200
    } else {
        $response.StatusCode = 404
    }
    $response.Close()
}
