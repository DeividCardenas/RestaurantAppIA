-- ============================================
-- Script para crear usuario mesero (waiter)
-- Ejecutar en Supabase SQL Editor
-- ============================================

-- PASO 1: Crear el usuario en Auth (si no existe)
-- Ve a Authentication > Users > Add user
-- Email: waiter@test.com
-- Password: (elige una contraseña, ej: Waiter123!)
-- Auto confirm user: YES

-- PASO 2: Crear el perfil en la tabla users
-- Este script busca el usuario por email y crea su perfil automáticamente

INSERT INTO users (id, name, role, phone, created_at)
SELECT 
  au.id,
  'Mesero Test',
  'mesero',
  NULL,
  NOW()
FROM auth.users au
WHERE au.email = 'waiter@test.com'
ON CONFLICT (id) DO UPDATE
SET 
  name = 'Mesero Test',
  role = 'mesero';

-- Verificar que se creó correctamente
SELECT u.id, u.name, u.role, au.email, u.created_at
FROM users u
JOIN auth.users au ON u.id = au.id
WHERE u.role = 'mesero';

-- ============================================
-- ALTERNATIVA: Si ya tienes el UUID del usuario
-- ============================================
-- Si ya creaste waiter@test.com en Authentication:
-- 1. Copia el UUID del usuario desde Authentication > Users
-- 2. Reemplaza 'PEGA-AQUI-EL-UUID' y ejecuta:

/*
INSERT INTO users (id, name, role, phone, created_at)
VALUES (
  'PEGA-AQUI-EL-UUID',
  'Mesero Test',
  'mesero',
  NULL,
  NOW()
);
*/

-- ============================================
-- BONUS: Actualizar usuario existente a mesero
-- ============================================
-- Si tienes un usuario existente y quieres cambiar su rol:

/*
UPDATE users
SET role = 'mesero', name = 'Mesero Test'
WHERE id = 'PEGA-AQUI-EL-UUID';
*/

-- O por email:
/*
UPDATE users
SET role = 'mesero', name = 'Mesero Test'
WHERE id IN (
  SELECT id FROM auth.users WHERE email = 'usuario@ejemplo.com'
);
*/
