param(
    [string]$DeviceId,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$FlutterArgs
)

$previousGradleHome = $env:GRADLE_USER_HOME
$env:GRADLE_USER_HOME = Join-Path $PSScriptRoot '.tool_state\gradle'

Push-Location $PSScriptRoot
try {
    $nearbyConfig = Join-Path $PSScriptRoot '.tool_state/nearby.json'
    $defines = @()
    if (Test-Path -LiteralPath $nearbyConfig) {
        $defines += "--dart-define-from-file=$nearbyConfig"
    }
    if ($DeviceId) {
        & flutter run -d $DeviceId @defines @FlutterArgs
    } else {
        & flutter run @defines @FlutterArgs
    }
    $flutterExitCode = $LASTEXITCODE
} finally {
    Pop-Location
    $env:GRADLE_USER_HOME = $previousGradleHome
}
exit $flutterExitCode
