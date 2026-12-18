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

    Context 'Get-XKCDConsoleWidth Tests' {

        # The real width depends on whatever console (if any) is running the tests, so this only checks that
        # a usable width always comes back -- the console's own, or the 80 column fallback without one.
        It 'Returns a positive column count' {
            $Result = & $ModuleObj { Get-XKCDConsoleWidth }

            $Result | Should -BeOfType [int]
            $Result | Should -BeGreaterThan 0
        }
    }
}
