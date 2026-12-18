function Wait-XKCDConsoleWidthSettled {
    <#
    .SYNOPSIS
        Waits until the console window's width stops changing (unchanged for a few polls in a row) and returns
        it. Used by Read-XKCDConsoleKey and Read-XKCDConsoleLine once they've noticed a resize, so dragging a
        window edge redraws once when you let go rather than at every intermediate size along the way.
    #>
    [cmdletbinding()]
    [OutputType([int])]
    Param(
        # How long to wait between polls, in milliseconds.
        [int]
        $IntervalMilliseconds = 50,

        # How many polls in a row the width must stay the same for before it counts as settled.
        [int]
        $StablePolls = 4
    )

    $Width = Get-XKCDConsoleWidth
    $Stable = 0
    while ($Stable -lt $StablePolls) {
        Start-Sleep -Milliseconds $IntervalMilliseconds
        $NewWidth = Get-XKCDConsoleWidth
        if ($NewWidth -eq $Width) { $Stable++ } else { $Width = $NewWidth; $Stable = 0 }
    }

    $Width
}
