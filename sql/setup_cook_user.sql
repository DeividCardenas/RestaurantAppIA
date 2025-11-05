-- ============================================
-- Script para crear usuario cocinero completo
-- Ejecutar en Supabase SQL Editor
-- ============================================

-- PASO 1: Crear el usuario en Auth (si no existe)
-- NOTA: Supabase no permite crear usuarios via SQL directamente en auth.users
-- Debes usar uno de estos métodos:

-- Método 1: Usar la interfaz de Supabase
-- Ve a Authentication > Users > Add user
-- Email: cook@test.com
-- Password: (elige una contraseña, ej: Cook123!)
-- Auto confirm user: YES

-- Método 2: Usar el registro desde la app Flutter
-- Solo agrega temporalmente en register_form.dart la opción de rol "cocinero"

-- PASO 2: Una vez creado en Auth, ejecuta este SQL para crear el perfil

-- Inserta el perfil en la tabla users
INSERT INTO users (id, name, role, phone, created_at)
SELECT 
  au.id,
  'Cocinero Test',
  'cocinero',
  NULL,
  NOW()
FROM auth.users au
WHERE au.email = 'cook@test.com'
ON CONFLICT (id) DO UPDATE
SET 
  name = 'Cocinero Test',
  role = 'cocinero';

-- Verifica que se creó
SELECT u.id, u.name, u.role, au.email, u.created_at
FROM users u
JOIN auth.users au ON u.id = au.id
WHERE u.role = 'cocinero';

-- ============================================
-- ALTERNATIVA: Si ya tienes el UUID del usuario
-- ============================================
-- Si ya creaste cook@test.com en Authentication pero sin perfil:

-- 1. Copia el UUID de cook@test.com desde la tabla Authentication > Users
-- 2. Reemplaza 'PEGA-AQUI-EL-UUID' y ejecuta:

/*
INSERT INTO users (id, name, role, phone, created_at)
VALUES (
  'PEGA-AQUI-EL-UUID',
  'Cocinero Test',
  'cocinero',
  NULL,
  NOW()
);
*/
