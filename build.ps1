<#
.SYNOPSIS
  Compile Market Stagger against the game API, run the scheduler checks and write jars\MarketStagger.jar.
#>
param(
    [string]$GameCore = 'E:\Dev\Starsector-0.98.5a-RC9\starsector-core'
)

$ErrorActionPreference = 'Stop'
$jdk = 'C:\Program Files\Java\jdk-17\bin'
$root = $PSScriptRoot
$build = Join-Path $root 'build'
$classes = Join-Path $build 'classes'
$testClasses = Join-Path $build 'test-classes'

Remove-Item -Recurse -Force $build -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $classes, $testClasses, (Join-Path $root 'jars') | Out-Null

$gameJars = @('starfarer.api.jar', 'log4j-1.2.9.jar', 'json.jar', 'lwjgl.jar', 'lwjgl_util.jar') |
    ForEach-Object { Join-Path $GameCore $_ }
$classpath = $gameJars -join ';'

$sources = Get-ChildItem (Join-Path $root 'src') -Recurse -Filter *.java | ForEach-Object FullName
& "$jdk\javac.exe" --release 17 -Xlint:all -cp $classpath -d $classes $sources
if ($LASTEXITCODE -ne 0) { throw 'javac failed for src' }

$tests = Get-ChildItem (Join-Path $root 'test') -Recurse -Filter *.java | ForEach-Object FullName
& "$jdk\javac.exe" --release 17 -cp $classes -d $testClasses $tests
if ($LASTEXITCODE -ne 0) { throw 'javac failed for test' }
& "$jdk\java.exe" -cp "$classes;$testClasses" marketstagger.StaggeredSchedulerTest
if ($LASTEXITCODE -ne 0) { throw 'scheduler checks failed' }

$jarPath = Join-Path $root 'jars\MarketStagger.jar'
Remove-Item -Force $jarPath -ErrorAction SilentlyContinue
& "$jdk\jar.exe" --create --file $jarPath -C $classes .
if ($LASTEXITCODE -ne 0) { throw 'jar failed' }
Write-Host "Built $jarPath"
