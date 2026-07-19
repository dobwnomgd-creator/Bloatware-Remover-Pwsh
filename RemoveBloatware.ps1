<#
.SINÓPSIS
    Elimina aplicaciones bloatware comunes del sistema Windows.
.DESCRIPCIÓN
    Busca en los AppxPackages del usuario actual y en los paquetes provisionados del sistema.
    Solo elimina aquellos cuyo nombre coincida con la lista predefinida.
.NOTAS
    Requiere PowerShell 5.1 y permisos de Administrador para eliminar paquetes provisionados.
#>

# Limpia la pantalla
Clear-Host

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   SCRIPT ELIMINADOR DE BLOATWARE" -ForegroundColor Cyan
Write-Host "   Version para PowerShell 5.1" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# --- LISTA DE BLOATWARE (Nombres parciales) ---
# Añade o quita elementos según prefieras.
# El script buscara coincidencias que contengan estos textos.
$BloatwareList = @(
    "BingWeather",        # Clima
    "BingNews",           # Noticias
    "BingSports",         # Deportes
    "BingFinance",        # Finanzas
    "MicrosoftSolitaireCollection", # Solitario
    "MicrosoftMinesweeper",          # Buscaminas
    "MicrosoftSudoku",               # Sudoku
    "CandyCrushSaga",                # Candy Crush
    "king.com.CandyCrush",           # Variante de Candy Crush
    "SpotifyMusic",                  # Spotify
    "DisneyMagicKingdoms",           # Disney
    "Facebook.Facebook",             # Facebook (versión antigua)
    "Twitter.Twitter",               # Twitter (versión antigua)
    "Duolingo",                      # Duolingo
    "Dropbox.Dropbox",               # Dropbox
    "XboxApp",                       # Xbox (la app principal)
    "Xbox.TCUI",                     # Componente Xbox
    "XboxGameOverlay",               # Superposición Xbox
    "XboxGamingOverlay",             # Superposición de juegos
    "XboxIdentityProvider",          # Identidad Xbox
    "XboxSpeechToTextOverlay",       # Dictado Xbox
    "Microsoft.OfficeHub",           # Office Hub (no Office completo)
    "Microsoft.People",              # Contactos (a veces no deseado)
    "Microsoft.SkypeApp",            # Skype (versión preinstalada)
    "Microsoft.ZuneMusic",           # Reproductor de música antiguo
    "Microsoft.ZuneVideo",           # Reproductor de video antiguo
    "Microsoft.GetHelp",             # Centro de ayuda
    "Microsoft.Messaging",           # Mensajería
    "Microsoft.Microsoft3DViewer",   # Visor 3D
    "Microsoft.OneConnect",          # OneConnect
    "Microsoft.Todos",               # To Do (si no lo usas)
    "Microsoft.WindowsFeedbackHub",  # Centro de comentarios
    "Microsoft.WindowsMaps",         # Mapas (si no lo usas)
    "Microsoft.WindowsSoundRecorder",# Grabadora de sonido
    "Microsoft.PowerAutomateDesktop" # Power Automate (a veces molesto)
)

Write-Host "Se buscarán aplicaciones que contengan estos nombres:" -ForegroundColor Yellow
$BloatwareList | ForEach-Object { Write-Host "  - $_" }
Write-Host ""

# --- CONFIRMACIÓN DEL USUARIO ---
$confirmacion = Read-Host "¿Deseas continuar con la desinstalación? (Escribe SI para continuar)"
if ($confirmacion -ne "SI") {
    Write-Host "Operación cancelada." -ForegroundColor Red
    exit
}

# --- FUNCION PARA ELIMINAR PAQUETES DEL USUARIO ACTUAL ---
Write-Host ""
Write-Host ">>> Eliminando paquetes del usuario actual..." -ForegroundColor Green

foreach ($bloat in $BloatwareList) {
    # Busca paquetes cuyo nombre contenga el texto actual
    $paquetes = Get-AppxPackage -AllUsers | Where-Object { $_.Name -like "*$bloat*" }
    
    if ($paquetes) {
        foreach ($pkg in $paquetes) {
            try {
                Write-Host "  Eliminando: $($pkg.Name)" -ForegroundColor Cyan
                Remove-AppxPackage -Package $pkg.PackageFullName -ErrorAction Stop
                Write-Host "    ¡Eliminado correctamente!" -ForegroundColor Green
            } catch {
                Write-Host "    Error al eliminar $($pkg.Name): $_" -ForegroundColor Red
            }
        }
    } else {
        Write-Host "  No se encontró ningún paquete con: $bloat" -ForegroundColor Gray
    }
}

# --- FUNCION PARA ELIMINAR PAQUETES PROVISIONADOS (requiere Administrador) ---
# Esto evita que se reinstalen al crear nuevas cuentas de usuario.
Write-Host ""
Write-Host ">>> Eliminando paquetes provisionados del sistema..." -ForegroundColor Green

# Verifica si el script se ejecuta como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if ($isAdmin) {
    foreach ($bloat in $BloatwareList) {
        $paquetesProv = Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like "*$bloat*" -or $_.PackageName -like "*$bloat*" }
        
        if ($paquetesProv) {
            foreach ($pkg in $paquetesProv) {
                try {
                    Write-Host "  Eliminando provisionado: $($pkg.DisplayName)" -ForegroundColor Cyan
                    Remove-AppxProvisionedPackage -Online -PackageName $pkg.PackageName -ErrorAction Stop
                    Write-Host "    ¡Eliminado del sistema!" -ForegroundColor Green
                } catch {
                    Write-Host "    Error al eliminar provisionado $($pkg.DisplayName): $_" -ForegroundColor Red
                }
            }
        }
    }
} else {
    Write-Host "  No se tienen permisos de Administrador. Omitiendo eliminación de paquetes provisionados." -ForegroundColor Yellow
    Write-Host "  (Esto significa que las apps podrían reinstalarse al crear un nuevo usuario de Windows)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   PROCESO FINALIZADO" -ForegroundColor Cyan
Write-Host "   Revisa los mensajes de error arriba." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Read-Host "Presiona Enter para salir"