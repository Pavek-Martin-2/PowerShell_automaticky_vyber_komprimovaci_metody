cls
<#
vyhodnoceni existence tri souboru
1) systemove soubor "tar.exe" zabudovanej primo do Windows
2) "zip.exe" spolecne se "unzip.exe"
na konci bude promena $co_pouzit
pricemz se uprednostuje systemovej "tar.exe"
#>

###################################################################

$adresar_old = "old" # pakovani adresar
$archiv_zip = "old.zip" # nazev archuvu zapakovaneho adresare


# cesta kde by mel byt ve windows build-in soubor "tar"
$path_tar = "C:\Windows\System32\tar.exe"
#$path_tar = "C:\Windows\System32\tar.exeee" # testovaci radek

$path_zip = "C:\tools\zip.exe"
#$path_zip = "C:\tools\zip.exeeee" # testovaci radek

$path_unzip = "C:\tools\unzip.exe"
#$path_unzip = "C:\tolls\unzip.exeee" # testovaci radek

################################################################################
$co_pouzit = "nic"

function TestZip ([string] $filename){
if ( -not ((Test-Path $filename) -like "True" )) {
Write-Warning "neni soubor $filename"
return
} # soubor neexistuje

Add-Type -AssemblyName System.IO.Compression.FileSystem
$chyba = $false
try {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($filename)
    foreach ($entry in $zip.Entries) {
        if ($entry.Name) { # preskoci prazdne slozky
            $stream = $entry.Open()
            $stream.CopyTo([System.IO.Stream]::Null)
            $stream.Close()
        }
    }
    $zip.Dispose()
} catch {
    $chyba = $true
    Write-Warning "poskozeny soubor v archivu: $($entry.FullName) ($($_.Exception.Message))"
}
if (-not $chyba) { Write-Output "archiv $filename je v poradku" }
} # konec funkce TestZip


$tar_exist = Test-Path $path_tar
#echo $tar_exist
if ($tar_exist -like "True") { 
#echo "nalezen soubor $path_tar"
$co_pouzit = "tar"
}else{
#Write-Warning "soubor $path neexistuje"
#Write-Warning "bude pouzit soubor 'zip.exe' a 'unzip.exe'"
$zip_exist = Test-Path $path_zip
$unzip_exist = Test-Path $path_unzip
#if ($zip_exist -like "True") { 
if (( $zip_exist -like "True" ) -and ( $unzip_exist -like "True" )){
# musej bejt oba najednou
#echo "zipovani o.k."
$co_pouzit = "zipovat"
}
}

Write-Host -ForegroundColor Yellow "co pouzit = $co_pouzit"
sleep 1
# prikazi pro "tar" a nebo pro "zip" + "unzip"

# zapakovani "tar" slozky "old" ktera je zde v adresari
# a to tak aby vznikla jako klasickej archiv "zip"
if ( $co_pouzit -like "tar"){
#& $path_tar "-acvf" "$archiv_zip" "$adresar_old" # & na zacatku musi bejt
& $path_tar "-acvf" "$archiv_zip" "$adresar_old" # > $null #tady $null nefungoval ? (takze zakazano vsude)
# predchozi radek hazi chybu ale pritom funguje dobre
# a navic jeste jenom v editoru ISE a v termimanu ne
<#
tar.exe : a old
At R:\tar_nebo_zip_13.ps1:81 char:1
#>

# sleep 60 # testovaci radek (edit hexa)
if ( $LASTEXITCODE -eq 0 ){ # $LASTEXITCODE = int32
echo "vytvoreni archivu 'zip' tarem OK"
TestZip $archiv_zip
}else{
Write-Error "chyba vytvoreni archivu tarem"
exit 1
}
}


# "tar" nenalezen a ostatni ano takze se jsde zipovat
if ( $co_pouzit -like "zipovat"){
& $path_zip "-r" "-9" "$archiv_zip" "$adresar_old" #> $null
if ( $LASTEXITCODE -eq 0 ){ # int32
echo "vytvoreni archivu $archiv_zip zipem OK"
}

#sleep 60 # testovaci radek (edit hexa)
if ( $LASTEXITCODE -eq 0 ){
& $path_unzip "-t" "$archiv_zip" #> $nul
}

if ( $LASTEXITCODE -eq 0 ){
echo "archiv $archiv_zip je v poradku"
}else{
Write-Warning "chyba testu archivu $archiv_zip"
}

} # if $co_pouzit -like

if ( $co_pouzit -like "nic"){
Write-Warning "nebyli nenalezeny protebne kompromacni utility"
sleep 3
exit 1
}


echo "konec"
sleep 3
