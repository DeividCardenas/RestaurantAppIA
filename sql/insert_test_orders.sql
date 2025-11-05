-- ============================================
-- Script para crear pedidos de prueba para mesero
-- Ejecutar en Supabase SQL Editor
-- ============================================

-- PASO 1: Obtener IDs necesarios
-- Encuentra el UUID del mesero
SELECT id, email, raw_user_meta_data->>'name' as name 
FROM auth.users 
WHERE email = 'waiter@test.com';

-- Encuentra IDs de platos disponibles
SELECT id, name, price 
FROM dishes 
LIMIT 5;

-- Encuentra IDs de mesas disponibles (opcional)
SELECT id, code, status 
FROM tables 
LIMIT 5;

-- ============================================
-- PASO 2: Insertar pedidos de prueba
-- ============================================

-- Reemplaza estos valores con los IDs reales de tu base de datos:
-- WAITER_UUID: el id del usuario waiter@test.com (de la primera query)
-- DISH_UUID_1, DISH_UUID_2: IDs de platos existentes
-- TABLE_UUID: ID de una mesa existente (opcional)

-- Ejemplo de pedidos:
INSERT INTO order_items (dish_id, quantity, status, created_by, created_at)
VALUES
  -- Pedido 1: Pendiente
  ('DISH_UUID_1', 2, 'pendiente', 'WAITER_UUID', NOW()),
  
  -- Pedido 2: En preparación
  ('DISH_UUID_2', 1, 'en preparación', 'WAITER_UUID', NOW() - INTERVAL '5 minutes'),
  
  -- Pedido 3: Listo
  ('DISH_UUID_1', 3, 'listo', 'WAITER_UUID', NOW() - INTERVAL '10 minutes');

-- Si tienes mesas, puedes agregar order_id (referencia a una orden):
-- INSERT INTO order_items (dish_id, quantity, status, created_by, order_id, created_at)
-- VALUES ('DISH_UUID_1', 2, 'pendiente', 'WAITER_UUID', 'ORDER_UUID', NOW());

-- ============================================
-- PASO 3: Verificar que se crearon
-- ============================================

-- Ver todos los pedidos del mesero
SELECT 
  oi.id,
  oi.dish_id,
  d.name as dish_name,
  oi.quantity,
  oi.status,
  oi.created_by,
  u.name as waiter_name,
  oi.created_at
FROM order_items oi
JOIN dishes d ON d.id = oi.dish_id
JOIN users u ON u.id = oi.created_by
WHERE oi.created_by IN (
  SELECT id FROM auth.users WHERE email = 'waiter@test.com'
)
ORDER BY oi.created_at DESC;

-- ============================================
-- SCRIPT AUTOMÁTICO (más fácil)
-- ============================================
-- Este script busca automáticamente los IDs y crea pedidos:

DO $$
DECLARE
  v_waiter_id UUID;
  v_dish_id UUID;
BEGIN
  -- Obtener ID del mesero
  SELECT id INTO v_waiter_id 
  FROM auth.users 
  WHERE email = 'waiter@test.com' 
  LIMIT 1;
  
  -- Obtener ID de un plato
  SELECT id INTO v_dish_id 
  FROM dishes 
  LIMIT 1;
  
  -- Insertar pedidos de prueba si tenemos los IDs
  IF v_waiter_id IS NOT NULL AND v_dish_id IS NOT NULL THEN
    INSERT INTO order_items (dish_id, quantity, status, created_by, created_at)
    VALUES
      (v_dish_id, 2, 'pendiente', v_waiter_id, NOW()),
      (v_dish_id, 1, 'en preparación', v_waiter_id, NOW() - INTERVAL '5 minutes'),
      (v_dish_id, 3, 'listo', v_waiter_id, NOW() - INTERVAL '10 minutes');
    
    RAISE NOTICE 'Se crearon 3 pedidos de prueba para waiter@test.com';
  ELSE
    RAISE NOTICE 'No se encontró el mesero o no hay platos en la BD';
  END IF;
END $$;

-- Verificar los pedidos creados
SELECT 
  oi.id,
  oi.quantity,
  oi.status,
  oi.created_at,
  d.name as dish_name
FROM order_items oi
LEFT JOIN dishes d ON d.id = oi.dish_id
WHERE oi.created_by IN (
  SELECT id FROM auth.users WHERE email = 'waiter@test.com'
)
ORDER BY oi.created_at DESC;
