# Script para crear la estructura de directorios necesaria
$directories = @(
    "lib\core\utils",
    "lib\features\weather\data\datasources",
    "lib\features\weather\domain\entities",
    "lib\features\weather\domain\repositories",
    "lib\features\weather\domain\usecases",
    "lib\features\weather\presentation\providers",
    "test\features\weather\data",
    "test\features\weather\domain",
    "test\features\weather\presentation",
    "assets\images",
    "assets\icons"
)

foreach ($dir in $directories) {
    $fullPath = Join-Path -Path $PSScriptRoot -ChildPath $dir
    if (-not (Test-Path -Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        Write-Host "Created directory: $fullPath"
    } else {
        Write-Host "Directory already exists: $fullPath"
    }
}

Write-Host "Directory structure created successfully!" -ForegroundColor Green
