# Pruebas con cURL - Flujo completo

**Requisito:** API corriendo en `http://localhost:3000` (`npm run start:dev`)

---

## Paso 1: Registrar usuario

```bash
curl -X POST http://localhost:3000/auth/register -H "Content-Type: application/json" -d "{\"email\":\"test@ejemplo.com\",\"password\":\"password123\",\"nombre\":\"Usuario Test\"}"
```

**Respuesta:** Copia el `accessToken` de la respuesta. Lo usarás como `TOKEN` en los siguientes comandos.

---

## Paso 2: Login (si el usuario ya existe)

```bash
curl -X POST http://localhost:3000/auth/login -H "Content-Type: application/json" -d "{\"email\":\"test@ejemplo.com\",\"password\":\"password123\"}"
```

Copia el `accessToken` de la respuesta.

---

## Paso 3: Obtener perfil (requiere JWT)

Reemplaza `TU_TOKEN` con el token del paso 1 o 2:

```bash
curl -X GET http://localhost:3000/auth/profile -H "Authorization: Bearer TU_TOKEN"
```

---

## Paso 4: Crear categoría

```bash
curl -X POST http://localhost:3000/categories -H "Content-Type: application/json" -H "Authorization: Bearer TU_TOKEN" -d "{\"nombre\":\"Electrónica\",\"descripcion\":\"Productos electrónicos y tecnología\",\"activa\":true}"
```

**Respuesta:** Anota el `id` de la categoría (ej: 1). Lo usarás como `CATEGORY_ID`.

---

## Paso 5: Listar categorías

```bash
curl -X GET http://localhost:3000/categories
```

---

## Paso 6: Crear producto

Reemplaza `CATEGORY_ID` con el id de la categoría (ej: 1):

```bash
curl -X POST http://localhost:3000/products -H "Content-Type: application/json" -H "Authorization: Bearer TU_TOKEN" -d "{\"nombre\":\"Laptop HP\",\"descripcion\":\"Laptop de alto rendimiento\",\"precio\":999.99,\"stock\":10,\"categoriaId\":CATEGORY_ID}"
```

**Respuesta:** Anota el `id` del producto (ej: 1). Lo usarás como `PRODUCT_ID`.

---

## Paso 7: Listar productos (paginación)

```bash
curl -X GET "http://localhost:3000/products?page=1&limit=5"
```

---

## Paso 8: Filtrar productos por categoría

```bash
curl -X GET "http://localhost:3000/products?categoryId=1"
```

---

## Paso 9: Buscar productos

```bash
curl -X GET "http://localhost:3000/products?search=laptop"
```

---

## Paso 10: Obtener producto por ID

```bash
curl -X GET http://localhost:3000/products/1
```

---

## Paso 11: Actualizar producto

```bash
curl -X PUT http://localhost:3000/products/1 -H "Content-Type: application/json" -H "Authorization: Bearer TU_TOKEN" -d "{\"nombre\":\"Laptop HP Pro\",\"precio\":1099.99,\"stock\":15}"
```

---

## Paso 12: Obtener categoría por ID

```bash
curl -X GET http://localhost:3000/categories/1
```

---

## Paso 13: Actualizar categoría

```bash
curl -X PUT http://localhost:3000/categories/1 -H "Content-Type: application/json" -H "Authorization: Bearer TU_TOKEN" -d "{\"nombre\":\"Electrónica y Computación\",\"descripcion\":\"Productos electrónicos, computadoras y tecnología\"}"
```

---

## Paso 14: Eliminar producto

```bash
curl -X DELETE http://localhost:3000/products/1 -H "Authorization: Bearer TU_TOKEN"
```

---

## Paso 15: Eliminar categoría

```bash
curl -X DELETE http://localhost:3000/categories/1 -H "Authorization: Bearer TU_TOKEN"
```

---

## Ejemplo completo en una sola línea (PowerShell)

```powershell
# 1. Registrar y guardar token
$r = Invoke-RestMethod -Uri "http://localhost:3000/auth/register" -Method Post -ContentType "application/json" -Body '{"email":"test@ejemplo.com","password":"password123","nombre":"Usuario Test"}'
$token = $r.accessToken

# 2. Crear categoría
$cat = Invoke-RestMethod -Uri "http://localhost:3000/categories" -Method Post -Headers @{Authorization="Bearer $token"} -ContentType "application/json" -Body '{"nombre":"Electrónica","descripcion":"Productos electrónicos","activa":true}'

# 3. Crear producto
$prod = Invoke-RestMethod -Uri "http://localhost:3000/products" -Method Post -Headers @{Authorization="Bearer $token"} -ContentType "application/json" -Body "{`"nombre`":`"Laptop`",`"descripcion`":`"Laptop HP`",`"precio`":999.99,`"stock`":10,`"categoriaId`":$($cat.id)}"

# 4. Listar todo
Invoke-RestMethod -Uri "http://localhost:3000/products" | ConvertTo-Json -Depth 5
```

---

## Ejecutar script automático

**PowerShell (Windows):**
```powershell
.\test-api.ps1
```

**Bash (Git Bash / WSL / Linux):**
```bash
bash test-api.sh
```
