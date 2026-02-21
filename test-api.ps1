# Script PowerShell para probar el flujo completo de la API
# Ejecutar con: .\test-api.ps1
# Requiere: API corriendo en http://localhost:3000

$BaseUrl = "http://localhost:3000"
$Headers = @{ "Content-Type" = "application/json" }

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "1. REGISTRAR USUARIO" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
$registerBody = '{"email":"test@ejemplo.com","password":"password123","nombre":"Usuario Test"}'
try {
    $registerResponse = Invoke-RestMethod -Uri "$BaseUrl/auth/register" -Method Post -Body $registerBody -Headers $Headers
    $Token = $registerResponse.accessToken
    $registerResponse | ConvertTo-Json
} catch {
    Write-Host "Usuario puede existir, intentando login..." -ForegroundColor Yellow
    $loginResponse = Invoke-RestMethod -Uri "$BaseUrl/auth/login" -Method Post -Body $registerBody -Headers $Headers
    $Token = $loginResponse.accessToken
    $loginResponse | ConvertTo-Json
}

Write-Host "`nToken: $($Token.Substring(0, [Math]::Min(50, $Token.Length)))..." -ForegroundColor Green
$AuthHeaders = @{ "Content-Type" = "application/json"; "Authorization" = "Bearer $Token" }

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "2. OBTENER PERFIL (con JWT)" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/auth/profile" -Method Get -Headers $AuthHeaders) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "3. CREAR CATEGORÍA" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
$categoryBody = '{"nombre":"Electrónica","descripcion":"Productos electrónicos y tecnología","activa":true}'
$categoryResponse = Invoke-RestMethod -Uri "$BaseUrl/categories" -Method Post -Body $categoryBody -Headers $AuthHeaders
$categoryResponse | ConvertTo-Json
$CategoryId = $categoryResponse.id

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "4. LISTAR CATEGORÍAS" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/categories" -Method Get) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "5. CREAR PRODUCTO" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
$productBody = "{`"nombre`":`"Laptop HP`",`"descripcion`":`"Laptop de alto rendimiento`",`"precio`":999.99,`"stock`":10,`"categoriaId`":$CategoryId}"
$productResponse = Invoke-RestMethod -Uri "$BaseUrl/products" -Method Post -Body $productBody -Headers $AuthHeaders
$productResponse | ConvertTo-Json
$ProductId = $productResponse.id

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "6. LISTAR PRODUCTOS (paginación)" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/products?page=1&limit=5" -Method Get) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "7. LISTAR PRODUCTOS (filtro por categoría)" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/products?categoryId=$CategoryId" -Method Get) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "8. BUSCAR PRODUCTOS" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/products?search=laptop" -Method Get) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "9. OBTENER PRODUCTO POR ID" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/products/$ProductId" -Method Get) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "10. ACTUALIZAR PRODUCTO" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
$updateProductBody = '{"nombre":"Laptop HP Pro","precio":1099.99,"stock":15}'
(Invoke-RestMethod -Uri "$BaseUrl/products/$ProductId" -Method Put -Body $updateProductBody -Headers $AuthHeaders) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "11. OBTENER CATEGORÍA POR ID" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/categories/$CategoryId" -Method Get) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "12. ACTUALIZAR CATEGORÍA" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
$updateCategoryBody = '{"nombre":"Electrónica y Computación","descripcion":"Productos electrónicos, computadoras y tecnología"}'
(Invoke-RestMethod -Uri "$BaseUrl/categories/$CategoryId" -Method Put -Body $updateCategoryBody -Headers $AuthHeaders) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "13. ELIMINAR PRODUCTO" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/products/$ProductId" -Method Delete -Headers $AuthHeaders) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "14. ELIMINAR CATEGORÍA" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
(Invoke-RestMethod -Uri "$BaseUrl/categories/$CategoryId" -Method Delete -Headers $AuthHeaders) | ConvertTo-Json

Write-Host "`n==========================================" -ForegroundColor Green
Write-Host "¡FLUJO COMPLETO EJECUTADO!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
