param([string]$Godot = "$PSScriptRoot\..\.tools\godot\Godot_v4.5-stable_win64_console.exe")
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$env:APPDATA = Join-Path $projectRoot '.tools\appdata'
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$failed = $false
foreach ($test in @('wardrobe_test', 'smoke_test', 'settings_test', 'settings_center_test', 'appearance_test', 'organic_grid_test', 'builder_test', 'validator_test', 'lab_test', 'detective_test', 'dossier_test', 'challenge_test', 'topic_quiz_test', 'courses_test', 'progress_test', 'effects_test', 'adventure_test', 'inorganic_test', 'series_test', 'domain_test', 'mobile_scroll_test', 'input_test')) {
    $arguments = @('--path', $projectRoot, '--script', "tests/$test.gd", '--quit-after', '480')
    # Touch-to-mouse emulation requires a real display server.
    if ($test -notin @('input_test','mobile_scroll_test')) { $arguments = @('--headless') + $arguments }
    $ErrorActionPreference = 'Continue'
    $output = & $Godot @arguments 2>&1 | Out-String
    $testExitCode = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    Write-Output $output
    if ($testExitCode -ne 0 -or $output -notmatch 'PASS:' -or $output -match 'SCRIPT ERROR|ERROR:|FAIL:') {
        $failed = $true
        Write-Output "FAILED: $test"
    }
}
if ($failed) { exit 1 }
Write-Output 'ALL TESTS PASSED'

