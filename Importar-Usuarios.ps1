Import-Module ActiveDirectory

# Ruta del CSV

Import-Module ActiveDirectory

# Ruta del CSV
$csvPath = "C:\datos\usuarios.csv"

# Leer CSV usando punto y coma
$usuarios = Import-Csv -Path $csvPath -Delimiter ";"

# Crear OU 'Alumnos' si no existe
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq 'Alumnos'" -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name "Alumnos" -Path "DC=salainformatica,DC=local"
}

# Ruta completa OU
$ou = "OU=Alumnos,DC=salainformatica,DC=local"

# Crear usuarios
foreach ($u in $usuarios) {
    if (-not $u.Username -or -not $u.Password) { continue }

    $nombreCompleto = "$($u.Nombre) $($u.Apellido)"
    $usuario = $u.Username.Trim()
    $password = $u.Password.Trim()
    $clave = (ConvertTo-SecureString $password -AsPlainText -Force)
    $upn = "$usuario@salainformatica.local"
    $correo = "$usuario@salainformatica.local"

    New-ADUser `
        -Name $nombreCompleto `
        -GivenName $u.Nombre `
        -Surname $u.Apellido `
        -SamAccountName $usuario `
        -UserPrincipalName $upn `
        -EmailAddress $correo `
        -AccountPassword $clave `
        -Path $ou `
        -Enabled $true `
        -ChangePasswordAtLogon $false `
        -PasswordNeverExpires $true
}
