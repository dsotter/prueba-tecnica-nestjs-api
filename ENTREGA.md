# Checklist de entrega - Prueba Técnica

## Antes de subir

- [ ] **Eliminar archivo `.env`** del directorio (no debe subirse, ya está en .gitignore)
- [ ] Verificar que `.env.example` existe y tiene placeholders (sin contraseñas reales)
- [ ] Probar que la API inicia: `npm run start:dev`
- [ ] Probar Swagger: http://localhost:3000/docs
- [ ] Ejecutar tests: `.\test-api.ps1`

## Crear repositorio

1. Crear repositorio público en **GitHub** o **GitLab**
2. Nombre sugerido: `prueba-tecnica-nestjs-api`

## Comandos Git

```bash
# 1. Inicializar repositorio
git init

# 2. Agregar todos los archivos
git add .

# 3. VERIFICAR: .env NO debe aparecer en "Changes to be committed"
git status

# 4. Primer commit
git commit -m "API NestJS - Gestión productos, categorías y autenticación JWT"

# 5. Conectar con tu repositorio:
git remote add origin https://github.com/dsotter/prueba-tecnica-nestjs-api.git

# 6. Subir (cambia 'main' por 'master' si tu repo usa master)
git branch -M main
git push -u origin main
```

> **PowerShell:** Usa `;` en lugar de `&&` para encadenar comandos, o ejecuta uno por uno.

## Enviar

Enviar el enlace del repositorio a:
- kgomez@horbath.com
- Vmunive@horbath.com
- Msalazar@horbath.com

## Importante

⚠️ **No actualizar el repositorio después del tiempo límite de 6 horas**
