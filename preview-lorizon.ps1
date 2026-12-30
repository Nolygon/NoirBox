$ErrorActionPreference = "Stop"
$runner = Join-Path $PSScriptRoot "build/noirbox.exe"
$apk = Join-Path $PSScriptRoot "../LorizonBrowser/build/LorizonBrowser.apk"
if (!(Test-Path -LiteralPath $runner) -or !(Test-Path -LiteralPath $apk)) {
    throw "Build NoirBox and the Lorizon Browser APK in sibling checkouts first."
}
& $runner run $apk
exit $LASTEXITCODE
