param(
    [string]$LauncherData = (Join-Path $env:APPDATA 'net.millida.launcher'),
    [string]$IrisJar = (Join-Path $LauncherData 'minecraft/profiles/Economy263/mods/iris-fabric-1.11.7+mc26.3.jar'),
    [string]$SodiumJar = (Join-Path (Split-Path -Parent $IrisJar) 'sodium-fabric-0.9.2+mc26.3.jar'),
    [string]$AnnotationsJar = (Join-Path $env:USERPROFILE '.gradle/caches/modules-2/files-2.1/org.jetbrains/annotations/26.0.2/c7ce3cdeda3d18909368dfe5977332dfad326c6d/annotations-26.0.2.jar')
)

$ErrorActionPreference = 'Stop'
$game = Join-Path $LauncherData 'engine16/game'
$jdk = Join-Path $game 'runtimes/java-runtime-epsilon-java25/bin'
$mixin = Join-Path $game 'libraries/net/fabricmc/sponge-mixin/0.17.5+mixin.0.8.7/sponge-mixin-0.17.5+mixin.0.8.7.jar'
$minecraft = Join-Path $game '26.3.jar'
$fastutil = Join-Path $game 'libraries/it/unimi/dsi/fastutil/8.5.18/fastutil-8.5.18.jar'
$libraries = @($minecraft, $IrisJar, $SodiumJar, $mixin, $AnnotationsJar, $fastutil)
foreach ($library in $libraries) {
    if (!(Test-Path -LiteralPath $library -PathType Leaf)) { throw "Missing build dependency: $library" }
}

$build = Join-Path $PSScriptRoot 'build'
$classes = Join-Path $build 'classes'
New-Item -ItemType Directory -Force -Path $classes | Out-Null
$output = Join-Path $build 'iterationt-redstone-fix-1.0.0+mc26.3.jar'
$source = Join-Path $PSScriptRoot 'src/main/java/dev/millida/iterationtfix/RedstoneLayerMixin.java'
& (Join-Path $jdk 'javac.exe') --release 25 -proc:none -classpath ($libraries -join [IO.Path]::PathSeparator) -d $classes $source
if ($LASTEXITCODE -ne 0) { throw 'Java compilation failed.' }
& (Join-Path $jdk 'jar.exe') --create --file $output -C $classes 'dev/millida/iterationtfix/RedstoneLayerMixin.class' -C (Join-Path $PSScriptRoot 'src/main/resources') .
if ($LASTEXITCODE -ne 0) { throw 'JAR packaging failed.' }
Write-Output $output
