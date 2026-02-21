# API Prueba Técnica - NestJS

API RESTful desarrollada con NestJS y TypeORM con PostgreSQL para gestión de productos, categorías y autenticación JWT.

---

## Verificación de criterios de evaluación

| Criterio | Estado | Detalle |
|----------|--------|---------|
| **Funcionalidad completa** | ✅ | CRUD productos y categorías implementado |
| **Autenticación** | ✅ | JWT con register, login y profile |
| **Arquitectura** | ✅ | Código modular (auth, categories, products) |
| **Validaciones** | ✅ | DTOs con class-validator en todos los endpoints |
| **Documentación** | ✅ | README completo + Swagger en `/docs` |

---

## Requisitos previos

- Node.js 18+
- PostgreSQL 14+
- npm o yarn

## Instalación

1. **Clonar el repositorio**
   ```bash
   git clone https://github.com/dsotter/prueba-tecnica-nestjs-api.git
   cd prueba-tecnica-nestjs-api
   ```

2. **Instalar dependencias**
   ```bash
   npm install
   ```

3. **Configurar variables de entorno**
   ```bash
   cp .env.example .env
   ```
   
   Editar el archivo `.env` con tus credenciales:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_USERNAME=postgres
   DB_PASSWORD=tu_password
   DB_DATABASE=prueba_tecnica_db

   JWT_SECRET=tu-clave-secreta-muy-segura
   JWT_EXPIRES_IN=1d

   PORT=3000
   ```

4. **Crear la base de datos**
   ```sql
   CREATE DATABASE prueba_tecnica_db;
   ```
   
   TypeORM creará las tablas automáticamente al iniciar (synchronize: true).

## Comandos para ejecutar

```bash
# Compilar
npm run build

# Desarrollo (con hot-reload)
npm run start:dev

# Producción
npm run start:prod
```

> **Nota:** Si `nest start` falla por dependencias del CLI, usa `npm run build` seguido de `node dist/main.js` para ejecutar.

## Documentación Swagger

Una vez iniciada la aplicación, accede a la documentación interactiva en:

**http://localhost:3000/docs**

Desde Swagger puedes probar todos los endpoints. Para los que requieren JWT:
1. Ejecuta `POST /auth/register` o `POST /auth/login`
2. Copia el `accessToken` de la respuesta
3. Haz clic en "Authorize" y pega el token

## Estructura del proyecto

```
src/
├── auth/                    # Módulo de autenticación JWT
│   ├── decorators/
│   ├── dto/
│   ├── guards/
│   ├── strategies/
│   ├── auth.controller.ts
│   ├── auth.service.ts
│   └── auth.module.ts
├── categories/              # Módulo de categorías
│   ├── dto/
│   ├── entities/
│   ├── categories.controller.ts
│   ├── categories.service.ts
│   └── categories.module.ts
├── products/                # Módulo de productos
│   ├── dto/
│   ├── entities/
│   ├── guards/
│   ├── products.controller.ts
│   ├── products.service.ts
│   └── products.module.ts
├── users/
│   └── entities/
├── app.module.ts
└── main.ts
```

**Archivos de prueba (raíz):**
- `test-api.ps1` - Script de pruebas para PowerShell
- `test-api.sh` - Script de pruebas para Bash
- `CURL-TEST.md` - Comandos cURL para pruebas manuales

## Endpoints disponibles

### Autenticación (`/auth`)
| Método | Ruta | Descripción | Auth |
|--------|------|-------------|------|
| POST | /auth/register | Registrar usuario | No |
| POST | /auth/login | Iniciar sesión | No |
| GET | /auth/profile | Obtener perfil | JWT |
| GET | /auth/users | Listar todos los usuarios | ADMIN |
| PATCH | /auth/users/:id/role | Cambiar rol de usuario | ADMIN |

### Categorías (`/categories`)
| Método | Ruta | Descripción | Auth |
|--------|------|-------------|------|
| GET | /categories | Listar categorías (con count de productos) | No |
| GET | /categories/:id | Obtener categoría por ID | No |
| POST | /categories | Crear categoría | JWT |
| PUT | /categories/:id | Actualizar categoría | JWT |
| DELETE | /categories/:id | Eliminar categoría | JWT |

### Productos (`/products`)
| Método | Ruta | Descripción | Auth |
|--------|------|-------------|------|
| GET | /products | Listar con paginación, filtros y búsqueda | No |
| GET | /products/low-stock | Productos con stock bajo | ADMIN |
| GET | /products/my-products | Mis productos (creados por mí) | JWT |
| GET | /products/:id | Obtener producto por ID | No |
| POST | /products | Crear producto (asigna creador) | JWT |
| PUT | /products/:id | Actualizar producto | Creador o ADMIN |
| PUT | /products/:id/stock | Actualizar solo stock | Creador o ADMIN |
| DELETE | /products/:id | Eliminar producto | Creador o ADMIN |

**Query params para GET /products/low-stock:**
- `threshold` (default: 10): Stock máximo para considerar "bajo"

**Query params para GET /products:**
- `page` (default: 1): Página actual
- `limit` (default: 10): Elementos por página
- `categoryId`: Filtrar por categoría
- `search`: Buscar en nombre y descripción

## Pruebas

### Script automático (PowerShell)
```powershell
.\test-api.ps1
```

### Script automático (Bash)
```bash
bash test-api.sh
```

### Comandos manuales
Ver archivo `CURL-TEST.md` para todos los comandos cURL del flujo completo.

### Pruebas Parte 2 (Roles y Ownership)
```powershell
.\test-api-parte2.ps1
```

---

## Reglas de negocio implementadas

### Categorías
- Nombre único (validación en crear/actualizar)
- No se puede eliminar si tiene productos asociados
- Count de productos incluido al listar

### Productos
- Precio debe ser mayor a 0
- Stock no puede ser negativo
- Categoría debe existir (validación con TypeORM)
- Eager loading de categoría en respuestas
- **Ownership:** Solo el creador o ADMIN puede actualizar, eliminar o modificar stock
- Al crear producto se asigna automáticamente el usuario autenticado como creador

### Usuarios
- Email único
- Password hasheado con bcrypt (10 rounds)
- Password no se devuelve en respuestas
- **Roles:** USER (default) y ADMIN
- Solo ADMIN puede listar usuarios y cambiar roles

## Entrega

- **Repositorio:** GitHub o GitLab (público)
- **Enviar enlace a:** kgomez@horbath.com, Vmunive@horbath.com, Msalazar@horbath.com
- **Tiempo límite:** No actualizar el repositorio después del tiempo límite

## Licencia

UNLICENSED
