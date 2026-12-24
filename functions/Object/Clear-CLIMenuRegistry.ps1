function Clear-CLIMenuRegistry {
    <#
    .SYNOPSIS
        Empties the menu button registry and the type alias registry.

    .DESCRIPTION
        Resets $Global:CLIMenuRegistry and $Global:CLIMenuTypeAliases to empty
        hashtables, along with their bookkeeping ($Global:CLIMenuRegistryShadow,
        $Global:CLIMenuTypeAliasOwners). Useful for tests and for a full reload of the menu definitions.

    .EXAMPLE
        Clear-CLIMenuRegistry

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0

        CHANGELOG:

        Version 1.1.0 - 2026-12-24 - Loïc Ade
            - Also resets the replaced-button store and the type alias owners.

        Version 1.0.0 - 2026-06-14 - Loïc Ade
            - Initial release.
    #>
    Param()
    $Global:CLIMenuRegistry    = @{}
    $Global:CLIMenuTypeAliases = @{}
    $Global:CLIMenuRegistryShadow  = @{}
    $Global:CLIMenuTypeAliasOwners = @{}
}
