-- ============================================
-- Script para actualizar created_by en pedidos existentes
-- Ejecutar en Supabase SQL Editor
-- ============================================

-- PASO 1: Ver el UUID del mesero
SELECT id, email, raw_user_meta_data->>'name' as name 
FROM auth.users 
WHERE email = 'waiter@test.com';

-- PASO 2: Ver los pedidos actuales (sin created_by)
SELECT id, dish_id, quantity, status, created_by, created_at
FROM order_items
ORDER BY created_at DESC
LIMIT 10;

-- PASO 3: Actualizar los pedidos existentes con el created_by del mesero
-- Esto asigna TODOS los pedidos sin created_by al usuario waiter@test.com
UPDATE order_items
SET created_by = (
  SELECT id FROM auth.users WHERE email = 'waiter@test.com' LIMIT 1
)
WHERE created_by IS NULL;

-- PASO 4: Verificar que se actualizaron
SELECT 
  oi.id,
  oi.quantity,
  oi.status,
  oi.created_by,
  u.name as waiter_name,
  au.email as waiter_email,
  oi.created_at
FROM order_items oi
LEFT JOIN users u ON u.id = oi.created_by
LEFT JOIN auth.users au ON au.id = oi.created_by
ORDER BY oi.created_at DESC
LIMIT 10;

-- ============================================
-- ALTERNATIVA: Si quieres asignar a un UUID específico
-- ============================================
/*
UPDATE order_items
SET created_by = 'PEGA-AQUI-EL-UUID-DEL-MESERO'
WHERE created_by IS NULL;
*/
