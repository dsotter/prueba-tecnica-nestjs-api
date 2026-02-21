# Script PowerShell - Pruebas Parte 2 (Roles y Ownership)
# Ejecutar: .\test-api-parte2.ps1
# Requiere: API corriendo en http://localhost:3000

$BaseUrl = "http://localhost:3000"
$Headers = @{ "Content-Type" = "application/json" }

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "PARTE 2 - Sistema de Roles y Ownership" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# El primer usuario registrado es automáticamente ADMIN
# Si la DB ya tiene usuarios (ej. de Parte 1), el primero fue hecho ADMIN por la migración
Write-Host "`n1. Obtener token ADMIN" -ForegroundColor Yellow
$adminBody = '{"email":"admin@test.com","password":"password123","nombre":"Admin"}'
$fallbackAdminBody = '{"email":"test@ejemplo.com","password":"password123"}'
try {
    $adminResp = Invoke-RestMethod -Uri "$BaseUrl/auth/register" -Method Post -Body $adminBody -Headers $Headers
    $adminToken = $adminResp.accessToken
    $adminId = $adminResp.user.id
    Write-Host "   Admin registrado (primer usuario): $adminId" -ForegroundColor Green
} catch {
    $adminResp = Invoke-RestMethod -Uri "$BaseUrl/auth/login" -Method Post -Body '{"email":"admin@test.com","password":"password123"}' -Headers $Headers
    $adminToken = $adminResp.accessToken
    $adminId = $adminResp.user.id
    $isAdmin = $adminResp.user.rol -eq "ADMIN"
    if (-not $isAdmin) {
        try {
            $adminResp = Invoke-RestMethod -Uri "$BaseUrl/auth/login" -Method Post -Body $fallbackAdminBody -Headers $Headers
            $adminToken = $adminResp.accessToken
            Write-Host "   Usando test@ejemplo.com como ADMIN (usuario de Parte 1)" -ForegroundColor Green
        } catch {
            Write-Host "   Advertencia: No hay usuario ADMIN. Usa DB limpia o promueve un usuario." -ForegroundColor Yellow
        }
    } else {
        Write-Host "   Admin existente" -ForegroundColor Green
    }
}

$AuthAdmin = @{ "Content-Type" = "application/json"; "Authorization" = "Bearer $adminToken" }

# Registrar user1 (USER normal)
Write-Host "`n2. Registrar user1 (USER)" -ForegroundColor Yellow
$user1Body = '{"email":"user1@test.com","password":"password123","nombre":"Usuario Normal"}'
try {
    $r1 = Invoke-RestMethod -Uri "$BaseUrl/auth/register" -Method Post -Body $user1Body -Headers $Headers
    $user1Token = $r1.accessToken
    Write-Host "   OK" -ForegroundColor Green
} catch {
    $r1 = Invoke-RestMethod -Uri "$BaseUrl/auth/login" -Method Post -Body '{"email":"user1@test.com","password":"password123"}' -Headers $Headers
    $user1Token = $r1.accessToken
    Write-Host "   OK - Login existente" -ForegroundColor Green
}

# Registrar user2
Write-Host "`n3. Registrar user2 (USER)" -ForegroundColor Yellow
$user2Body = '{"email":"user2@test.com","password":"password123","nombre":"Usuario 2"}'
try {
    $r2 = Invoke-RestMethod -Uri "$BaseUrl/auth/register" -Method Post -Body $user2Body -Headers $Headers
    $user2Token = $r2.accessToken
    Write-Host "   OK" -ForegroundColor Green
} catch {
    $r2 = Invoke-RestMethod -Uri "$BaseUrl/auth/login" -Method Post -Body '{"email":"user2@test.com","password":"password123"}' -Headers $Headers
    $user2Token = $r2.accessToken
    Write-Host "   OK - Login existente" -ForegroundColor Green
}

$Auth1 = @{ "Content-Type" = "application/json"; "Authorization" = "Bearer $user1Token" }
$Auth2 = @{ "Content-Type" = "application/json"; "Authorization" = "Bearer $user2Token" }

# Crear o obtener categoría
$catBody = '{"nombre":"Test Cat Parte2","descripcion":"Categoría test","activa":true}'
try {
    $category = Invoke-RestMethod -Uri "$BaseUrl/categories" -Method Post -Body $catBody -Headers $Auth1
    $catId = $category.id
} catch {
    $categories = Invoke-RestMethod -Uri "$BaseUrl/categories" -Method Get
    $catId = ($categories | Select-Object -First 1).id
}

# User1 crea producto
Write-Host "`n4. User1 crea producto (creador asignado)" -ForegroundColor Yellow
$prodBody = "{`"nombre`":`"Producto User1`",`"descripcion`":`"Creado por user1`",`"precio`":100,`"stock`":5,`"categoriaId`":$catId}"
$product = Invoke-RestMethod -Uri "$BaseUrl/products" -Method Post -Body $prodBody -Headers $Auth1
$prodId = $product.id
Write-Host "   Producto ID: $prodId" -ForegroundColor Green

# User1 edita su producto
Write-Host "`n5. User1 edita su propio producto" -ForegroundColor Yellow
$updateBody = '{"nombre":"Producto User1 Actualizado"}'
Invoke-RestMethod -Uri "$BaseUrl/products/$prodId" -Method Put -Body $updateBody -Headers $Auth1 | Out-Null
Write-Host "   OK" -ForegroundColor Green

# User2 intenta editar - 403
Write-Host "`n6. User2 intenta editar producto de User1 (403)" -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$BaseUrl/products/$prodId" -Method Put -Body $updateBody -Headers $Auth2
    Write-Host "   ERROR" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode -eq 403) { Write-Host "   OK - 403" -ForegroundColor Green }
}

# User2 intenta GET /auth/users - 403
Write-Host "`n7. User2 intenta GET /auth/users (403)" -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "$BaseUrl/auth/users" -Method Get -Headers $Auth2
    Write-Host "   ERROR" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode -eq 403) { Write-Host "   OK - 403" -ForegroundColor Green }
}

# Admin lista usuarios
Write-Host "`n8. Admin lista usuarios" -ForegroundColor Yellow
$users = Invoke-RestMethod -Uri "$BaseUrl/auth/users" -Method Get -Headers $AuthAdmin
Write-Host "   Usuarios: $($users.Count)" -ForegroundColor Green

# Admin edita producto de User1
Write-Host "`n9. Admin edita producto de User1" -ForegroundColor Yellow
Invoke-RestMethod -Uri "$BaseUrl/products/$prodId" -Method Put -Body '{"stock":20}' -Headers $AuthAdmin | Out-Null
Write-Host "   OK" -ForegroundColor Green

# GET my-products
Write-Host "`n10. User1 lista sus productos" -ForegroundColor Yellow
$myProds = Invoke-RestMethod -Uri "$BaseUrl/products/my-products" -Method Get -Headers $Auth1
Write-Host "   Productos: $($myProds.data.Count)" -ForegroundColor Green

# GET low-stock (admin)
Write-Host "`n11. Admin lista productos con stock bajo" -ForegroundColor Yellow
$lowStock = Invoke-RestMethod -Uri "$BaseUrl/products/low-stock?threshold=25" -Method Get -Headers $AuthAdmin
Write-Host "   Productos con stock < 25: $($lowStock.Count)" -ForegroundColor Green

# PUT stock
Write-Host "`n12. User1 actualiza stock de su producto" -ForegroundColor Yellow
Invoke-RestMethod -Uri "$BaseUrl/products/$prodId/stock" -Method Put -Body '{"stock":3}' -Headers $Auth1 | Out-Null
Write-Host "   OK" -ForegroundColor Green

Write-Host "`n==========================================" -ForegroundColor Green
Write-Host "Pruebas Parte 2 completadas" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
