function Read-XKCDConsoleLine {
    <#
    .SYNOPSIS
        Blocks until Enter is pressed and returns the line of text typed before it (with normal echo/editing,
        unlike Read-XKCDConsoleKey). A thin wrapper around [Console]::ReadLine so Start-XKCD's -Number prompt
        can be mocked in tests.

    .DESCRIPTION
        With -Width, reads the line a key at a time instead (echoing it as it's typed), so it can also watch
        for the console window being resized while waiting -- used by Start-XKCD's admin console. If the
        window's width no longer matches -Width, returns an object with Resized = $true and Text set to
        whatever had been typed so far, so the caller can redraw to fit and then call again with -Text to
        carry on where the user left off. Supports Backspace, Escape (clears the line), and Up/Down to recall
        earlier entries from -History.
    #>
    [cmdletbinding()]
    Param(
        # The console width the caller last drew at. Omit to simply block until a line is entered.
        [int]
        $Width,

        # Text already typed before a resize interrupted the previous call, to echo and carry on from.
        [string]
        $Text = '',

        # Previously entered lines (oldest first) that Up/Down step back and forth through.
        [string[]]
        $History = @()
    )

    if (-not $Width) { return [Console]::ReadLine() }

    $Buffer = [System.Text.StringBuilder]::new($Text)
    $HistoryIndex = $History.Count
    [Console]::Out.Write($Text)

    # Replaces what's been typed so far with $NewText, both on screen and in $Buffer.
    $ReplaceBuffer = {
        Param([string]$NewText)
        $Erase = $Buffer.Length
        [Console]::Out.Write(("`b" * $Erase) + (' ' * $Erase) + ("`b" * $Erase) + $NewText)
        [void]$Buffer.Clear().Append($NewText)
    }

    while ($true) {
        try {
            $KeyAvailable = [Console]::KeyAvailable
        }
        catch {
            # KeyAvailable throws when input is redirected, so there's no way to wait for input and watch the
            # width at the same time -- just block for the rest of the line instead.
            $Rest = [Console]::ReadLine()
            if ($null -eq $Rest -and $Buffer.Length -eq 0) { return $null }
            return $Buffer.ToString() + $Rest
        }

        if ($KeyAvailable) {
            $Key = [Console]::ReadKey($true)

            switch ($Key.Key) {
                'Enter' {
                    [Console]::Out.Write([Environment]::NewLine)
                    return $Buffer.ToString()
                }
                'Backspace' {
                    if ($Buffer.Length -gt 0) {
                        [void]$Buffer.Remove($Buffer.Length - 1, 1)
                        [Console]::Out.Write("`b `b")
                    }
                }
                'Escape' { & $ReplaceBuffer '' }
                'UpArrow' {
                    if ($HistoryIndex -gt 0) { $HistoryIndex--; & $ReplaceBuffer $History[$HistoryIndex] }
                }
                'DownArrow' {
                    if ($HistoryIndex -lt $History.Count) {
                        $HistoryIndex++
                        & $ReplaceBuffer $(if ($HistoryIndex -lt $History.Count) { $History[$HistoryIndex] } else { '' })
                    }
                }
                default {
                    if (-not [char]::IsControl($Key.KeyChar)) {
                        [void]$Buffer.Append($Key.KeyChar)
                        [Console]::Out.Write($Key.KeyChar)
                    }
                }
            }
            continue
        }

        if ((Get-XKCDConsoleWidth) -ne $Width) {
            # Reported even if the window ends up back at its original width, since some terminals reflow
            # (and so scramble) what's already on screen when it's made narrower, even temporarily.
            Wait-XKCDConsoleWidthSettled | Out-Null
            return [pscustomobject]@{ Resized = $true; Text = $Buffer.ToString() }
        }

        Start-Sleep -Milliseconds 50
    }
}
