@{
    # Reglas desactivadas a proposito en este proyecto.
    ExcludeRules = @(
        # Es un script interactivo de consola: Write-Host (con color) es su interfaz.
        'PSAvoidUsingWriteHost',
        # Las funciones Install-/Update-/Start- son internas; la simulacion la da -DryRun.
        'PSUseShouldProcessForStateChangingFunctions',
        # Select-Launchers devuelve varios elementos a proposito.
        'PSUseSingularNouns'
    )
}
