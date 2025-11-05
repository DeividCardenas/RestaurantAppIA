-- Script para crear perfil de usuario cocinero
-- Ejecutar en Supabase SQL Editor

-- Primero, encuentra el UUID del usuario cook@test.com en auth.users
-- Luego reemplaza 'TU-UUID-AQUI' con ese valor

-- Opción 1: Si conoces el UUID
INSERT INTO users (id, name, role, phone, created_at)
VALUES (
  'TU-UUID-AQUI', -- Reemplazar con el UUID de auth.users
  'Cocinero Test',
  'cocinero',
  NULL,
  NOW()
);

-- Opción 2: Crear automáticamente usando el email (más fácil)
-- Este script busca el UUID automáticamente
INSERT INTO users (id, name, role, phone, created_at)
SELECT 
  id,
  'Cocinero Test',
  'cocinero',
  NULL,
  NOW()
FROM auth.users
WHERE email = 'cook@test.com'
ON CONFLICT (id) DO UPDATE
SET 
  name = 'Cocinero Test',
  role = 'cocinero';

-- Verificar que se creó correctamente
SELECT * FROM users WHERE role = 'cocinero';
