param([string]$GodotExe = 'D:\game developement\Godot_v4.7.2-stable_win64_console.exe')
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if (!(Test-Path -LiteralPath $GodotExe)) { throw 'Godot executable not found. Supply -GodotExe with your actual executable path.' }
$log = Join-Path $root 'validation.log'
& $GodotExe --headless --path $root --editor --import 2>&1 | Tee-Object -FilePath $log
$importCode = $LASTEXITCODE
& $GodotExe --headless --path $root --quit-after 120 2>&1 | Tee-Object -FilePath $log -Append
$runCode = $LASTEXITCODE
if ($importCode -ne 0 -or $runCode -ne 0 -or (Select-String -Path $log -Pattern 'SCRIPT ERROR|Parse Error|ERROR:')) {
    Write-Host 'Validation found errors. Share validation.log.' -ForegroundColor Red
    exit 1
}
Write-Host 'Import and startup log has no matching errors. Play-test all missions separately.' -ForegroundColor Green
