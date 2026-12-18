function Show-XKCDAdminConsole {
    <#
    .SYNOPSIS
        Start-XKCD's secret easter egg: press ` (backtick) while browsing to drop into a fake admin console
        that presents the local comic archive (XKCD.json) as a navigable filesystem, mounted at
        /<year>/<month>/<num>.json. Refreshes that cache (via Update-XKCDCache) on entry so the filesystem
        reflects the latest comics, then runs its own read-eval-print loop (via Invoke-XKCDAdminCommand) until
        the user exits, optionally returning a comic number to jump to (from "open"/"view").
    #>
    [cmdletbinding()]
    Param(
        # Path to the comic data cache to browse -- the same file used by -Offline, browsed here regardless
        # of whether the current Start-XKCD session is actually running in -Offline mode.
        [Parameter(Mandatory)]
        [string]
        $CachePath,

        # The console width to center the banner within, same as Start-XKCD's main view (Show-XKCDTuiFrame).
        # Defaults to 80 if not specified, e.g. when calling this function directly outside of Start-XKCD.
        # Re-measured whenever the console window is resized while the admin console is open, at which point
        # the banner is re-centered and the session so far is redrawn to fit.
        [int]
        $Width = 80,

        # A pre-selected seasonal emoji to flank the banner with (see Get-XKCDBanner), so Start-XKCD can show
        # the same one across redraws for the rest of the session instead of re-randomizing on every frame.
        # Pass $null (or omit) to pick a new random one for the current month.
        [string]
        $Seasonal
    )

    $esc = [char]27
    $Green = "$esc[1;92m"
    $Blue = "$esc[1;94m"
    $Reset = "$esc[0m"
    $NewLine = [Environment]::NewLine

    $BannerParams = if ($PSBoundParameters.ContainsKey('Seasonal')) { @{ Seasonal = $Seasonal } } else { @{} }
    $Banner = Get-XKCDBanner @BannerParams

    # Everything written below the banner, so the whole session can be replayed after the window is resized:
    # the screen is cleared and the banner re-centered for the new width, then this is written back out as-is.
    $Transcript = [System.Text.StringBuilder]::new()

    $WriteTranscript = {
        Param([string]$Text)
        [Console]::Out.Write($Text)
        [void]$Transcript.Append($Text)
    }

    $WriteScreen = {
        try {
            [Console]::Clear()
        }
        catch {
            Write-Verbose 'Unable to clear the console (e.g. output redirected); continuing without clearing.'
        }

        Write-XKCDCenteredLine -Width $Width
        foreach ($BannerLine in $Banner.Lines) {
            Write-XKCDCenteredLine -Width $Width -Text "${Green}$BannerLine${Reset}"
        }
        Write-XKCDCenteredLine -Width $Width -Text "${esc}[2m$($Banner.Tagline)${Reset}"
        [Console]::Out.Write($NewLine)
        [Console]::Out.Write($Transcript.ToString())
    }

    & $WriteScreen

    & $WriteTranscript "${Green}Connecting to the xkcd mainframe...${Reset}$NewLine"
    & $WriteTranscript "${Green}Updating local comic cache...${Reset}$NewLine"

    # Refreshes the local cache with any new comics before browsing it, so the virtual filesystem reflects
    # what's actually on xkcd.com rather than however stale the cache happened to be. Swallowed on failure
    # (e.g. no network connectivity) so the console still comes up and browses whatever's cached already.
    try {
        Update-XKCDCache -CachePath $CachePath -ErrorAction Stop
    }
    catch {
        Write-Verbose 'Unable to refresh the comic cache (e.g. no network connectivity); continuing with the existing local cache.'
    }

    & $WriteTranscript "${Green}Access granted.${Reset}$NewLine"
    & $WriteTranscript $NewLine
    & $WriteTranscript "You've found the secret XKCD admin console.$NewLine"
    & $WriteTranscript "The local comic archive is mounted at / -- browse it like a filesystem: /<year>/<month>/<num>.json$NewLine"
    & $WriteTranscript "Type 'help' for a list of commands, or 'exit' to return to the comic.$NewLine"
    & $WriteTranscript $NewLine

    $Comic = @()
    try {
        $Comic = @(Get-XKCDOfflineComic -CachePath $CachePath -ErrorAction Stop)
    }
    catch {
        & $WriteTranscript "mount: ${CachePath}: No such file or directory$NewLine"
        & $WriteTranscript "(Run Update-XKCDCache first to create a local archive to browse.)$NewLine"
        & $WriteTranscript $NewLine
    }

    $Path = @()
    $History = [System.Collections.Generic.List[string]]::new()

    while ($true) {
        $PathDisplay = if ($Path.Count -eq 0) { '/' } else { '/' + ($Path -join '/') }
        & $WriteTranscript "${Green}root@xkcd${Reset}:${Blue}$PathDisplay${Reset}# "

        $Pending = ''
        while ($true) {
            $Line = Read-XKCDConsoleLine -Width $Width -Text $Pending -History $History.ToArray()

            # The window was resized while typing: redraw everything to fit (the transcript already ends with
            # this prompt), then carry on reading the same line from where the user left off.
            if ($Line -is [pscustomobject] -and $Line.Resized) {
                $Pending = $Line.Text
                $Width = Get-XKCDConsoleWidth
                & $WriteScreen
                continue
            }
            break
        }
        if ($null -eq $Line) { return $null }

        [void]$Transcript.Append("$Line$NewLine")
        if ($Line.Trim()) { $History.Add($Line) }

        $Result = Invoke-XKCDAdminCommand -Comic $Comic -Path $Path -Line $Line

        foreach ($OutputLine in $Result.Output) {
            & $WriteTranscript "$OutputLine$NewLine"
        }

        $Path = $Result.Path

        if ($Result.Exit) { return $Result.Jump }
    }
}
