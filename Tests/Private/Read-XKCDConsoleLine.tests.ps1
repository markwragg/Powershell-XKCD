if (-not $PSScriptRoot) { $PSScriptRoot = Split-Path $MyInvocation.MyCommand.Path -Parent }

$PSVersion = $PSVersionTable.PSVersion.Major

Describe "Unit Tests PS$PSVersion" {

    BeforeAll {
        $Root = "$PSScriptRoot/../.."
        $Module = 'xkcd'

        Get-Module $Module | Remove-Module -Force -ErrorAction SilentlyContinue
        Import-Module "$Root/$Module" -Force

        $ModuleObj = Get-Module $Module
    }

    Context 'Read-XKCDConsoleLine Tests' {

        # Read-XKCDConsoleLine exists purely so Read-XKCDComicNumberPrompt's blocking console input can be
        # mocked in tests -- there's nothing meaningful to assert about [Console]::ReadLine itself without
        # real typed input, so this just confirms the wrapper is callable and mockable.
        It 'Can be mocked to simulate typed input without blocking' {
            Mock -ModuleName $Module Read-XKCDConsoleLine { '353' }

            $Result = & $ModuleObj { Read-XKCDConsoleLine }

            $Result | Should -Be '353'
        }

        # With -Width, it reads a key at a time so it can watch for resizes -- but KeyAvailable throws when
        # input is redirected (as it is under test), in which case it falls back to a plain ReadLine for the
        # rest of the line, keeping anything carried over via -Text.
        It 'Falls back to ReadLine when input is redirected, keeping text carried over via -Text' {
            $OriginalIn = [Console]::In
            try {
                [Console]::SetIn([System.IO.StringReader]::new("2006/01`n"))
                $OriginalOut = [Console]::Out
                [Console]::SetOut([System.IO.StringWriter]::new())
                try {
                    $Result = & $ModuleObj { Read-XKCDConsoleLine -Width 80 -Text 'cd ' }
                }
                finally {
                    [Console]::SetOut($OriginalOut)
                }
            }
            finally {
                [Console]::SetIn($OriginalIn)
            }

            $Result | Should -Be 'cd 2006/01'
        }
    }
}
