#!/bin/bash
# Script para probar el flujo completo de la API
# Ejecutar con: bash test-api.sh
# Requiere: API corriendo en http://localhost:3000

BASE_URL="http://localhost:3000"

echo "=========================================="
echo "1. REGISTRAR USUARIO"
echo "=========================================="
REGISTER_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/register" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@ejemplo.com","password":"password123","nombre":"Usuario Test"}')
echo "$REGISTER_RESPONSE" | head -c 500
echo ""

# Extraer token (requiere jq: npm install -g jq)
TOKEN=$(echo "$REGISTER_RESPONSE" | jq -r '.accessToken')
if [ "$TOKEN" = "null" ] || [ -z "$TOKEN" ]; then
  echo "Error: No se pudo obtener el token. ¿El usuario ya existe? Prueba con login."
  LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d '{"email":"test@ejemplo.com","password":"password123"}')
  TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.accessToken')
fi

echo ""
echo "Token obtenido: ${TOKEN:0:50}..."
echo ""

echo "=========================================="
echo "2. OBTENER PERFIL (con JWT)"
echo "=========================================="
curl -s -X GET "$BASE_URL/auth/profile" \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

echo "=========================================="
echo "3. CREAR CATEGORÍA"
echo "=========================================="
CATEGORY_RESPONSE=$(curl -s -X POST "$BASE_URL/categories" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"nombre":"Electrónica","descripcion":"Productos electrónicos y tecnología","activa":true}')
echo "$CATEGORY_RESPONSE" | jq .
CATEGORY_ID=$(echo "$CATEGORY_RESPONSE" | jq -r '.id')
echo ""

echo "=========================================="
echo "4. LISTAR CATEGORÍAS"
echo "=========================================="
curl -s -X GET "$BASE_URL/categories" | jq .
echo ""

echo "=========================================="
echo "5. CREAR PRODUCTO"
echo "=========================================="
PRODUCT_RESPONSE=$(curl -s -X POST "$BASE_URL/products" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"nombre\":\"Laptop HP\",\"descripcion\":\"Laptop de alto rendimiento\",\"precio\":999.99,\"stock\":10,\"categoriaId\":$CATEGORY_ID}")
echo "$PRODUCT_RESPONSE" | jq .
PRODUCT_ID=$(echo "$PRODUCT_RESPONSE" | jq -r '.id')
echo ""

echo "=========================================="
echo "6. LISTAR PRODUCTOS (paginación)"
echo "=========================================="
curl -s -X GET "$BASE_URL/products?page=1&limit=5" | jq .
echo ""

echo "=========================================="
echo "7. LISTAR PRODUCTOS (filtro por categoría)"
echo "=========================================="
curl -s -X GET "$BASE_URL/products?categoryId=$CATEGORY_ID" | jq .
echo ""

echo "=========================================="
echo "8. BUSCAR PRODUCTOS"
echo "=========================================="
curl -s -X GET "$BASE_URL/products?search=laptop" | jq .
echo ""

echo "=========================================="
echo "9. OBTENER PRODUCTO POR ID"
echo "=========================================="
curl -s -X GET "$BASE_URL/products/$PRODUCT_ID" | jq .
echo ""

echo "=========================================="
echo "10. ACTUALIZAR PRODUCTO"
echo "=========================================="
curl -s -X PUT "$BASE_URL/products/$PRODUCT_ID" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"nombre":"Laptop HP Pro","precio":1099.99,"stock":15}' | jq .
echo ""

echo "=========================================="
echo "11. OBTENER CATEGORÍA POR ID"
echo "=========================================="
curl -s -X GET "$BASE_URL/categories/$CATEGORY_ID" | jq .
echo ""

echo "=========================================="
echo "12. ACTUALIZAR CATEGORÍA"
echo "=========================================="
curl -s -X PUT "$BASE_URL/categories/$CATEGORY_ID" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"nombre":"Electrónica y Computación","descripcion":"Productos electrónicos, computadoras y tecnología"}' | jq .
echo ""

echo "=========================================="
echo "13. ELIMINAR PRODUCTO"
echo "=========================================="
curl -s -X DELETE "$BASE_URL/products/$PRODUCT_ID" \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

echo "=========================================="
echo "14. ELIMINAR CATEGORÍA"
echo "=========================================="
curl -s -X DELETE "$BASE_URL/categories/$CATEGORY_ID" \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

echo "=========================================="
echo "¡FLUJO COMPLETO EJECUTADO!"
echo "=========================================="
