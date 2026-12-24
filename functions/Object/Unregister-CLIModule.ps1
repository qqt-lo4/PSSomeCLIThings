function Unregister-CLIModule {
    <#
    .SYNOPSIS
        Removes every menu button, object property and type alias a module registered.

    .DESCRIPTION
        Undoes the registrations made by a module through Register-CLIMenuButton,
        Register-CLIObjectProperty and Register-CLIMenuTypeAlias (each records its
        calling module). Call it before Remove-Module to unload a module's UI at
        runtime: the next object dialog no longer shows its buttons and properties.

        When the module had replaced an entry of another module under the same
        (Type, Name), that entry is restored in place (same position in the menu or
        property list). Entries the module replaced that were themselves replaced
        later are dropped from the replaced-entry store, so they never come back.

        A type alias is removed only when no remaining module declares it.

    .PARAMETER Name
        Name of the module whose registrations are removed (as reported by Get-Module).
        Entries registered outside any module (empty module name) are never removed.

    .OUTPUTS
        None.

    .EXAMPLE
        Unregister-CLIModule -Name "SCCM"
        Remove-Module -Name "SCCM"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        CHANGELOG:

        Version 1.0.0 - 2026-12-24 - Loïc Ade
            - Initial release. Runtime unregistration of a module's menu buttons,
              object properties and type aliases, with restoration of replaced entries.
    #>
    Param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name
    )
    Begin {
        function Remove-RegistryModuleEntry {
            Param(
                [hashtable]$Registry,
                [hashtable]$Shadow,
                [string]$Module
            )
            if ($Registry -isnot [hashtable]) { return }
            foreach ($sType in @($Registry.Keys)) {
                $hTypeShadow = $null
                if ($Shadow -is [hashtable]) { $hTypeShadow = $Shadow[$sType] }
                foreach ($sName in @($Registry[$sType].Keys)) {
                    # Direct assignment: an if-expression would unroll the ArrayList.
                    $aStack = $null
                    if ($hTypeShadow) { $aStack = $hTypeShadow[$sName] }
                    # Forget the module's entries that were themselves replaced.
                    if ($aStack) {
                        for ($i = $aStack.Count - 1; $i -ge 0; $i--) {
                            if ($aStack[$i].Module -eq $Module) { $aStack.RemoveAt($i) }
                        }
                    }
                    if ($Registry[$sType][$sName].Module -eq $Module) {
                        if ($aStack -and ($aStack.Count -gt 0)) {
                            # Restore the entry it had replaced (assignment keeps the position).
                            $iLast = $aStack.Count - 1
                            $Registry[$sType][$sName] = $aStack[$iLast]
                            $aStack.RemoveAt($iLast)
                        } else {
                            $Registry[$sType].Remove($sName)
                        }
                    }
                    # An empty ArrayList is falsy: test for $null explicitly.
                    if (($null -ne $aStack) -and ($aStack.Count -eq 0)) {
                        $hTypeShadow.Remove($sName)
                    }
                }
                if ($Registry[$sType].Count -eq 0) {
                    $Registry.Remove($sType)
                }
                if (($null -ne $hTypeShadow) -and ($hTypeShadow.Count -eq 0)) {
                    $Shadow.Remove($sType)
                }
            }
        }
    }
    Process {
        Remove-RegistryModuleEntry -Registry $Global:CLIMenuRegistry -Shadow $Global:CLIMenuRegistryShadow -Module $Name
        Remove-RegistryModuleEntry -Registry $Global:CLIPropertyRegistry -Shadow $Global:CLIPropertyRegistryShadow -Module $Name

        if ($Global:CLIMenuTypeAliasOwners -is [hashtable]) {
            foreach ($sKey in @($Global:CLIMenuTypeAliasOwners.Keys)) {
                $aOwners = @($Global:CLIMenuTypeAliasOwners[$sKey] | Where-Object { $_ -ne $Name })
                if ($aOwners.Count -gt 0) {
                    $Global:CLIMenuTypeAliasOwners[$sKey] = $aOwners
                    continue
                }
                $Global:CLIMenuTypeAliasOwners.Remove($sKey)
                $sType, $sIsAlso = $sKey -split '\|', 2
                if (($Global:CLIMenuTypeAliases -is [hashtable]) -and $Global:CLIMenuTypeAliases.ContainsKey($sType)) {
                    $aAliases = @($Global:CLIMenuTypeAliases[$sType] | Where-Object { $_ -ne $sIsAlso })
                    if ($aAliases.Count -gt 0) {
                        $Global:CLIMenuTypeAliases[$sType] = $aAliases
                    } else {
                        $Global:CLIMenuTypeAliases.Remove($sType)
                    }
                }
            }
        }
    }
    End {
    }
}
