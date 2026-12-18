function Read-XKCDConsoleKey {
    <#
    .SYNOPSIS
        Blocks until a key is pressed and returns it, without echoing it to the console. A thin wrapper around
        [Console]::ReadKey so Start-XKCD's input handling can be mocked in tests.

    .DESCRIPTION
        With -Width, also watches for the console window being resized while waiting: if its width no longer
        matches -Width, returns $null instead of a key so the caller can redraw to fit the window. Waits
        for the width to stop changing first, so dragging a window edge redraws once when you let go rather
        than on every intermediate size along the way.
    #>
    [cmdletbinding()]
    [OutputType([System.ConsoleKeyInfo])]
    Param(
        # The console width the caller last drew at. Omit to simply block until a key is pressed.
        [int]
        $Width
    )

    if (-not $Width) { return [Console]::ReadKey($true) }

    while ($true) {
        try {
            if ([Console]::KeyAvailable) { return [Console]::ReadKey($true) }
        }
        catch {
            # KeyAvailable throws when input is redirected, so there's no way to wait for a key and watch the
            # width at the same time -- just block for the key instead.
            return [Console]::ReadKey($true)
        }

        if ((Get-XKCDConsoleWidth) -ne $Width) {
            Wait-XKCDConsoleWidthSettled | Out-Null
            # Reported even if the window ended up back at its original width, since some terminals reflow
            # (and so scramble) what's already on screen when it's made narrower, even temporarily.
            return $null
        }

        Start-Sleep -Milliseconds 50
    }
}
