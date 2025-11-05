-- ============================================
-- Verificar pedidos para página de Caja
-- ============================================

-- 1. Ver todos los pedidos sin filtro de estado
SELECT 
  oi.id,
  oi.dish_id,
  d.name as dish_name,
  oi.quantity,
  oi.status,
  oi.table_id,
  t.number as table_number,
  oi.created_by,
  u.name as created_by_name,
  oi.created_at
FROM order_items oi
LEFT JOIN dishes d ON d.id = oi.dish_id
LEFT JOIN tables t ON t.id = oi.table_id
LEFT JOIN users u ON u.id = oi.created_by
ORDER BY oi.created_at DESC
LIMIT 20;

-- 2. Contar pedidos por estado
SELECT 
  status,
  COUNT(*) as cantidad
FROM order_items
GROUP BY status
ORDER BY status;

-- 3. Si no hay pedidos, crear algunos de prueba
-- (Descomenta si necesitas crear pedidos)
/*
DO $$
DECLARE
  v_waiter_id UUID;
  v_cook_id UUID;
  v_dish_id UUID;
  v_table_id UUID;
BEGIN
  -- Obtener IDs
  SELECT id INTO v_waiter_id FROM auth.users WHERE email = 'waiter@test.com' LIMIT 1;
  SELECT id INTO v_cook_id FROM auth.users WHERE email = 'cook@test.com' LIMIT 1;
  SELECT id INTO v_dish_id FROM dishes LIMIT 1;
  SELECT id INTO v_table_id FROM tables LIMIT 1;
  
  -- Crear pedidos de prueba si tenemos los IDs
  IF v_waiter_id IS NOT NULL AND v_dish_id IS NOT NULL THEN
    INSERT INTO order_items (dish_id, quantity, status, created_by, table_id, created_at)
    VALUES
      (v_dish_id, 2, 'pendiente', v_waiter_id, v_table_id, NOW()),
      (v_dish_id, 1, 'en preparación', v_waiter_id, v_table_id, NOW() - INTERVAL '15 minutes'),
      (v_dish_id, 3, 'listo', v_waiter_id, v_table_id, NOW() - INTERVAL '20 minutes'),
      (v_dish_id, 2, 'entregado', v_waiter_id, v_table_id, NOW() - INTERVAL '25 minutes'),
      (v_dish_id, 1, 'pagado', v_waiter_id, v_table_id, NOW() - INTERVAL '30 minutes');
    
    RAISE NOTICE 'Se crearon 5 pedidos de prueba';
  ELSE
    RAISE NOTICE 'No se encontraron IDs necesarios';
  END IF;
END $$;
*/
