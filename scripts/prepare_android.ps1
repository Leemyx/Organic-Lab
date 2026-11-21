$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$activity = Join-Path $projectRoot 'android/build/src/com/godot/game/GodotApp.java'
if (-not (Test-Path -LiteralPath $activity -PathType Leaf)) {
    throw 'Install the Godot 4.5 Android Build Template before preparing the AAB.'
}

$source = [IO.File]::ReadAllText($activity)
$marker = '// Organic Lab: forward predictive Back on Android 16.'
if ($source.Contains($marker)) {
    Write-Output 'The Android Back callback is already installed.'
    exit 0
}

$anchor = [regex]'(?m)^\s*super\.onCreate\(savedInstanceState\);'
$anchors = $anchor.Matches($source)
if ($anchors.Count -ne 1) {
    throw 'The installed Android activity does not match the Godot 4.5 template.'
}

$callback = @'

		// Organic Lab: forward predictive Back on Android 16.
		if (android.os.Build.VERSION.SDK_INT >= 36 && getApplicationInfo().targetSdkVersion >= 36) {
			getOnBackPressedDispatcher().addCallback(this, new androidx.activity.OnBackPressedCallback(true) {
				@Override
				public void handleOnBackPressed() {
					Godot engine = getGodot();
					if (engine != null) {
						engine.onBackPressed();
					}
				}
			});
		}
'@
$position = $anchors[0].Index + $anchors[0].Length
[IO.File]::WriteAllText($activity, $source.Insert($position, $callback), [Text.UTF8Encoding]::new($false))
Write-Output 'Installed the Android Back callback in the Gradle template.'
