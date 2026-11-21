if (Test-Path "C:\Program Files\Java\jdk-23") {
    $env:JAVA_HOME = "C:\Program Files\Java\jdk-23"
    $env:Path = "$env:JAVA_HOME\bin;$env:Path"
}
java -version
$up   = ".\cli-upload\build\install\cli-upload\bin\cli-upload.bat"
$down = ".\cli-download\build\install\cli-download\bin\cli-download.bat"
$jar  = "samples\utils.jar"

# Pokrece se sa .\demo-network.ps1 au Windows PowerShellu, iz korena projekta
# Pre pokretanja: .\gradlew packageAll
# Svaki put se pravi novi folder na serveru, jer init odbija folder koji vec ima sadrzaj

$server = "192.168.124.28"
$user   = "sk2026"
$root   = "demo-repo-" + (Get-Date -Format "yyyyMMdd-HHmmss")

$sec   = Read-Host "Lozinka za $user@$server" -AsSecureString
$pass  = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
$mreza = @("--host", $server, "--user", $user, "--password", $pass, "--root", $root)

function Step($tekst) { Write-Host "`n>>> $tekst" -ForegroundColor Cyan; Read-Host "Enter" | Out-Null }

Remove-Item out-network-nearest, out-network-newest -Recurse -Force -ErrorAction SilentlyContinue

Step "Inicijalizacija i konfiguracija repozitorijuma na serveru $server (folder: $root)"
& $up NETWORK init @mreza
& $up NETWORK configure samples\pravila.json @mreza

Step "Upload komponenti: D (dve verzije), T (test), O (opciona), A, Y, X"
& $up NETWORK upload $jar rs:D:1.0 @mreza
& $up NETWORK upload $jar rs:D:2.0 @mreza
& $up NETWORK upload $jar rs:T:1.0 @mreza
& $up NETWORK upload $jar rs:O:1.0 @mreza
& $up NETWORK upload $jar rs:A:1.0 --deps "rs:D:1.0:compile,rs:T:1.0:test,rs:O:1.0:compile:optional" @mreza
& $up NETWORK upload $jar rs:Y:1.0 --deps "rs:D:2.0:compile" @mreza
& $up NETWORK upload $jar rs:X:1.0 --deps "rs:Y:1.0:compile" @mreza

Step "Pretraga (u drugom terminalu mozes da proveris fajlove na serveru: ssh $user@$server, pa ls -R $root)"
& $up NETWORK list @mreza
& $up NETWORK list rs @mreza
& $up NETWORK list rs D @mreza
& $up NETWORK deps rs:A:1.0 @mreza

Step "Preuzimanje, strategija NEAREST (D 1.0 jer je bliza korenu; T i O se ne preuzimaju)"
& $down NETWORK download samples\demo-spisak.txt out-network-nearest --strategy nearest @mreza

Step "Preuzimanje, strategija NEWEST (D 2.0 jer je novija)"
& $down NETWORK download samples\demo-spisak.txt out-network-newest --strategy newest @mreza
