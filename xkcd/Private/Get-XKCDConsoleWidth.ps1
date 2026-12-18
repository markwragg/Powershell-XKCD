function Get-XKCDConsoleWidth {
    <#
    .SYNOPSIS
        Returns the console window's current width in columns, or 80 if there's no console window to measure
        (e.g. output redirected). Used by Start-XKCD to size its interface, and to notice when the window has
        been resized so it can redraw to fit.
    #>
    [cmdletbinding()]
    Param()

    try {
        if ([Console]::WindowWidth -gt 0) { return [Console]::WindowWidth }
    }
    catch {
        Write-Verbose 'No console window available (e.g. output redirected), falling back to the default width'
    }

    80
}
