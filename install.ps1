# dazzle installer for Windows -- https://github.com/rschleitzer/dazzle
#
#   irm https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.ps1 | iex
#
# Puts the programs of a release -- dazzle, onsgmls and dssslls, built and
# ready to run -- under one directory of yours, %USERPROFILE%\.dazzle, and
# its bin directory on your PATH. Nothing is built, no administrator rights
# are asked for, and nothing is written outside your profile: not even a
# temporary file (the download is unpacked inside .dazzle and moved into
# place), and the PATH that is changed is your own, not the machine's.
#
#   .dazzle\bin\dazzle.exe     the engine
#   .dazzle\bin\onsgmls.exe    the parser
#   .dazzle\bin\dssslls.exe    the language server for DSSSL stylesheets
#   .dazzle\xml.dcl            the SGML declaration for XML
#   .dazzle\dsssl\             the catalog and the DTDs that read a stylesheet
#   .dazzle\LICENSE, VERSION, README.txt
#
# The programs are handed out for Windows 10 and newer on x64 and for
# Windows 11 on arm64, and load nothing but what Windows brings.
#
# Options -- as parameters where the script is run as a file, or in the
# environment where it is piped:
#   -Version <tag>   that release (2026-12-24-0123abc), not the newest   DAZZLE_VERSION
#   -Prefix <dir>    another directory than %USERPROFILE%\.dazzle         DAZZLE_PREFIX
#   -From <where>    take the archive from a directory of this machine --
#                    one you downloaded yourself -- or from another
#                    address than GitHub's                                DAZZLE_INSTALL_BASE
#   -NoPath          leave the PATH alone and say the directory           DAZZLE_NO_MODIFY_PATH=1
#   -Uninstall       remove what this script installed, and its entry
#                    in your PATH                                         DAZZLE_UNINSTALL=1
#   -Help            say these options, and do nothing                    DAZZLE_HELP=1
#
# -Uninstall takes away the files this script laid into the directory, and
# the directory if nothing else is in it. Under the directory it lays into
# without -Prefix it also takes %USERPROFILE%\.cache\dazzle, where the engine
# keeps the catalog it carries; with -Prefix that is left alone -- it is
# every dazzle's of this user, not that installation's.
#
#   $env:DAZZLE_UNINSTALL = '1'; irm https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.ps1 | iex
#
# What is checked: the archive against the SHA-256 published beside it,
# before it is unpacked; and that the engine starts on this machine, before
# anything installed earlier is replaced. A run that fails leaves what was
# there as it was.
#
# The programs are not signed. A file this script fetches carries no mark of
# having come from the network, so Windows starts the programs without its
# SmartScreen asking; an archive you downloaded with a browser does carry
# it, and handed to this script with -From the mark is taken off the files
# it unpacks (Unblock-File) -- you have then decided to trust the checksum
# and this repository, for nobody else vouches for the programs. Where
# Smart App Control is on, Windows starts no unsigned program at all, and
# no script changes that.
#
# Written for Windows PowerShell 5.1, which every Windows 10 has.
param(
    [string]$Version = $env:DAZZLE_VERSION,
    [string]$Prefix = $env:DAZZLE_PREFIX,
    [string]$From = $env:DAZZLE_INSTALL_BASE,
    [switch]$NoPath,
    [switch]$Uninstall,
    [switch]$Help
)

# what -Help says: it stands here and not only at the head, which a script
# that came through a pipe has no file to read from
if ($Help.IsPresent -or $env:DAZZLE_HELP -eq '1') {
    Write-Host @'
dazzle installer for Windows -- https://github.com/rschleitzer/dazzle

  irm https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.ps1 | iex
  powershell -ExecutionPolicy Bypass -File install.ps1 <options>

Puts dazzle, onsgmls and dssslls of a release under %USERPROFILE%\.dazzle
and its bin directory on your PATH. Nothing is built, no administrator
rights are asked for, nothing is written outside your profile.

  -Version <tag>   that release (2026-12-24-0123abc), not the newest   DAZZLE_VERSION
  -Prefix <dir>    another directory than %USERPROFILE%\.dazzle         DAZZLE_PREFIX
  -From <where>    take the archive from a directory of this machine,
                   or from another address than GitHub's               DAZZLE_INSTALL_BASE
  -NoPath          leave the PATH alone and say the directory          DAZZLE_NO_MODIFY_PATH=1
  -Uninstall       remove what this script installed and its entry in
                   your PATH; without -Prefix also
                   %USERPROFILE%\.cache\dazzle, the engine's catalog   DAZZLE_UNINSTALL=1
  -Help            say this, and do nothing                            DAZZLE_HELP=1

Where the script is piped into iex, an option is said in the environment:
  $env:DAZZLE_VERSION = '2026-12-24-0123abc'; irm ... | iex

For Windows 10 and newer on x64 and Windows 11 on arm64. The programs are
not signed; the README says what that means.
'@
    if ($MyInvocation.MyCommand.Path) { exit 0 }
    return
}

function Install-Dazzle {
    param([string]$Version, [string]$Prefix, [string]$From, [bool]$NoPath, [bool]$Uninstall)
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    function Say([string]$m) { Write-Host "dazzle-install: $m" }

    $repository = 'https://github.com/rschleitzer/dazzle'
    $programs = @('dazzle', 'onsgmls', 'dssslls')
    $usual = [System.IO.Path]::GetFullPath((Join-Path $env:USERPROFILE '.dazzle'))
    if (-not $Prefix) { $Prefix = $usual }
    $Prefix = [System.IO.Path]::GetFullPath($Prefix)
    $bin = Join-Path $Prefix 'bin'

    # the entries of the user's own PATH, as they are written there
    function UserPath { $p = [Environment]::GetEnvironmentVariable('Path', 'User'); if ($p) { $p -split ';' | Where-Object { $_ } } }

    if ($Uninstall) {
        $stamp = Join-Path $Prefix 'VERSION'
        if (-not (Test-Path $stamp) -or -not ((Get-Content $stamp -TotalCount 1) -match '^dazzle ')) {
            Say "error: no dazzle is installed in $Prefix (there is no VERSION file of it there)"
            return $false
        }
        foreach ($p in $programs) { Remove-Item -Force (Join-Path $bin "$p.exe") -ErrorAction SilentlyContinue }
        foreach ($f in 'xml.dcl', 'LICENSE', 'VERSION', 'README.txt') { Remove-Item -Force (Join-Path $Prefix $f) -ErrorAction SilentlyContinue }
        foreach ($f in 'catalog', 'dsssl.dtd', 'style-sheet.dtd', 'fot.dtd', 'builtins.dsl') { Remove-Item -Force (Join-Path $Prefix "dsssl\$f") -ErrorAction SilentlyContinue }
        Get-ChildItem -Force $Prefix -Filter '.install.*' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
        foreach ($d in (Join-Path $Prefix 'dsssl'), $bin, $Prefix) {
            if ((Test-Path $d) -and -not (Get-ChildItem -Force $d)) { Remove-Item -Force $d }
        }
        if (Test-Path $Prefix) { Say "removed dazzle from $Prefix; what else lies there was left" } else { Say "removed $Prefix" }
        # what the engine laid out for itself at its first run. It is one
        # for every dazzle of this user, so it goes with the installation
        # at the usual place and no other.
        $cache = Join-Path $env:USERPROFILE '.cache\dazzle'
        if (Test-Path $cache) {
            if ($Prefix -eq $usual) {
                Remove-Item -Recurse -Force $cache
                Say "removed $cache, where the engine kept its catalog"
            } else {
                Say "left $cache, the engine's catalog: another dazzle of yours may use it"
            }
        }
        $entries = @(UserPath)
        if ($entries -contains $bin) {
            [Environment]::SetEnvironmentVariable('Path', (@($entries | Where-Object { $_ -ne $bin }) -join ';'), 'User')
            Say "took $bin out of your PATH"
        }
        return $true
    }

    # The machine's architecture, not this PowerShell's: an x64 PowerShell on
    # an arm64 Windows says AMD64 of itself; the machine's own value is in
    # the registry.
    $machine = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $machine = $env:PROCESSOR_ARCHITEW6432 }
    try {
        $native = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
        if ($native) { $machine = $native }
    } catch { }
    if ($machine -eq 'ARM64') { $arch = 'arm64' }
    elseif ($machine -eq 'AMD64') { $arch = 'x86_64' }
    else { Say "error: the programs are handed out for x64 and arm64 Windows; this is $machine. The README says how to build them."; return $false }
    $system = "windows-$arch"

    $lying = [bool]($From -and (Test-Path $From -PathType Container))
    if ($lying) { $From = (Resolve-Path $From).Path }
    if (-not $From) { $From = "$repository/releases/download" }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    # which release
    if (-not $Version) {
        if ($lying) {
            # the newest archive for this system that lies there
            $one = Get-ChildItem $From -Filter "dazzle-*-$system.zip" | Where-Object { $_.Name -match "^dazzle-\d{4}-\d{2}-\d{2}-[0-9a-f]+-$system\.zip$" } | Sort-Object Name | Select-Object -Last 1
            if (-not $one) { Say "error: no archive for $system lies in $From"; return $false }
            $Version = $one.Name.Substring(7, $one.Name.Length - 7 - "-$system.zip".Length)
        } else {
            # where .../releases/latest leads to
            try {
                $request = [System.Net.HttpWebRequest]::Create("$repository/releases/latest")
                $request.AllowAutoRedirect = $false
                $request.Method = 'HEAD'
                $request.UserAgent = 'dazzle-install'
                $response = $request.GetResponse()
                $where = $response.Headers['Location']
                $response.Close()
            } catch { $where = $null }
            if ($where -and $where -match '/releases/tag/([^/]+)$') { $Version = $Matches[1] }
            else { Say "error: cannot read which release is the newest ($repository/releases/latest) -- name one with -Version or DAZZLE_VERSION"; return $false }
        }
    }
    $archive = "dazzle-$Version-$system.zip"

    # everything is made inside the prefix: nothing of this run lies elsewhere
    New-Item -ItemType Directory -Force $Prefix | Out-Null
    $work = Join-Path $Prefix (".install." + [System.Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force $work | Out-Null
    try {
        $zip = Join-Path $work $archive
        $sum = "$zip.sha256"
        if ($lying) {
            if (-not (Test-Path (Join-Path $From $archive))) { Say "error: no $archive in $From"; return $false }
            Copy-Item (Join-Path $From $archive) $zip
            if (Test-Path (Join-Path $From "$archive.sha256")) { Copy-Item (Join-Path $From "$archive.sha256") $sum }
        } else {
            Say "fetching $From/$Version/$archive"
            try { Invoke-WebRequest -UseBasicParsing -Uri "$From/$Version/$archive" -OutFile $zip }
            catch { Say "error: could not fetch $archive -- is there a release $Version, and has it an archive for ${system}? ($repository/releases; DAZZLE_VERSION or -Version names another release)"; return $false }
            try { Invoke-WebRequest -UseBasicParsing -Uri "$From/$Version/$archive.sha256" -OutFile $sum } catch { }
        }

        # the checksum published beside the archive, before anything is unpacked
        if (-not (Test-Path $sum)) { Say "error: no checksum beside ${archive}: it is not installed unchecked"; return $false }
        $want = ((Get-Content $sum -TotalCount 1).Trim() -split '\s+')[0].ToLower()
        if ($want -notmatch '^[0-9a-f]{64}$') { Say "error: $archive.sha256 holds no SHA-256"; return $false }
        $got = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLower()
        if ($got -ne $want) { Say "error: the checksum of $archive is not the one published beside it: the download is damaged, or not what was released"; return $false }

        # an archive that came through a browser carries the mark of it, and
        # Windows would ask about every program out of it
        Unblock-File $zip
        Expand-Archive -Path $zip -DestinationPath $work -Force
        $unpacked = Join-Path $work "dazzle-$Version-$system"
        if (-not (Test-Path (Join-Path $unpacked 'dazzle.exe'))) { Say "error: $archive is not laid out as a release of dazzle is"; return $false }
        Get-ChildItem -Recurse -File $unpacked | Unblock-File

        # the engine starts here, or nothing is installed
        $ErrorActionPreference = 'Continue'
        $said = ('' | & (Join-Path $unpacked 'dazzle.exe') -v 2>&1 | ForEach-Object { "$_" } | Select-Object -First 1)
        $ErrorActionPreference = 'Stop'
        if ("$said" -notmatch 'version') {
            Say "error: the engine of $archive does not start on this machine ($said). It is built for Windows 10 and newer on x64 and Windows 11 on arm64. The README says how to build it."
            return $false
        }
        $said = "$said" -replace '^.*:I: ', ''

        # into place
        New-Item -ItemType Directory -Force $bin | Out-Null
        $installed = @()
        foreach ($p in $programs) {
            $source = Join-Path $unpacked "$p.exe"
            $target = Join-Path $bin "$p.exe"
            if (Test-Path $source) {
                try { Move-Item -Force $source $target }
                catch { Say "error: cannot write $target -- is the program running? ($($_.Exception.Message))"; return $false }
                $installed += $p
            } else {
                # a release from before the program was in the archives
                Remove-Item -Force $target -ErrorAction SilentlyContinue
                Say "this release has no $p"
            }
        }
        foreach ($f in 'xml.dcl', 'LICENSE', 'VERSION', 'README.txt') {
            if (Test-Path (Join-Path $unpacked $f)) { Move-Item -Force (Join-Path $unpacked $f) (Join-Path $Prefix $f) }
            else { Remove-Item -Force (Join-Path $Prefix $f) -ErrorAction SilentlyContinue }
        }
        if (Test-Path (Join-Path $unpacked 'dsssl')) {
            $dsssl = Join-Path $Prefix 'dsssl'
            if (Test-Path $dsssl) { Remove-Item -Recurse -Force $dsssl }
            Move-Item (Join-Path $unpacked 'dsssl') $dsssl
        }

        Say "installed $($installed -join ' ') into $bin"
        Say $said
        if ($NoPath) {
            Say "your PATH is left alone: put $bin on it"
        } else {
            $entries = @(UserPath)
            if ($entries -notcontains $bin) {
                [Environment]::SetEnvironmentVariable('Path', (@($entries) + $bin -join ';'), 'User')
                Say "$bin is on your PATH now; a terminal opened from here on sees it"
            }
            # this session too
            if (($env:Path -split ';') -notcontains $bin) { $env:Path = "$env:Path;$bin" }
        }
        $dcl = Join-Path $Prefix 'xml.dcl'
        if (Test-Path $dcl) {
            Say "the SGML declaration for XML lies at $dcl -- name it before an XML document:"
            Write-Host ""
            Write-Host "    dazzle -t pdf -o out.pdf -d style.dsl `"$dcl`" document.xml"
            Write-Host ""
        }
        Say "to see that the engine is found: dazzle --help  (dazzle -v says its version and then reads a document)"
        if ($Prefix -eq $usual) { Say "to remove it all again: `$env:DAZZLE_UNINSTALL = '1' and this script once more (as a file: install.ps1 -Uninstall)" }
        else { Say "to remove it all again: `$env:DAZZLE_UNINSTALL = '1' and `$env:DAZZLE_PREFIX = '$Prefix' and this script once more (as a file: install.ps1 -Prefix '$Prefix' -Uninstall)" }
        return $true
    } finally {
        Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
    }
}

$dazzleInstalled = Install-Dazzle -Version $Version -Prefix $Prefix -From $From `
    -NoPath ($NoPath.IsPresent -or $env:DAZZLE_NO_MODIFY_PATH -eq '1') `
    -Uninstall ($Uninstall.IsPresent -or $env:DAZZLE_UNINSTALL -eq '1')
# As a file (powershell -File install.ps1) the exit code says how it went;
# piped into iex there is no file, and `exit` would close the terminal.
if ($MyInvocation.MyCommand.Path) {
    if ($dazzleInstalled -eq $true) { exit 0 } else { exit 1 }
}
