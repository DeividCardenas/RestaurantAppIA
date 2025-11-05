-- ============================================
-- Script para agregar columna created_by a order_items
-- Ejecutar en Supabase SQL Editor
-- ============================================

-- Agregar columna created_by (UUID del usuario que creó el pedido)
ALTER TABLE order_items
ADD COLUMN IF NOT EXISTS created_by UUID;

-- Opcional: Agregar foreign key constraint para mantener integridad
-- (Descomenta si quieres asegurar que created_by siempre sea un usuario válido)
/*
ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_created_by 
FOREIGN KEY (created_by) 
REFERENCES auth.users(id) 
ON DELETE SET NULL;
*/

-- Opcional: Crear índice para mejorar consultas por created_by
CREATE INDEX IF NOT EXISTS idx_order_items_created_by 
ON order_items(created_by);

-- Verificar que la columna se agregó correctamente
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'order_items'
ORDER BY ordinal_position;

-- ============================================
-- OPCIONAL: Si necesitas otras columnas relacionadas
-- ============================================

-- Agregar customer_name si no existe (para pedidos sin mesa asignada)
ALTER TABLE order_items
ADD COLUMN IF NOT EXISTS customer_name TEXT;

-- Verificar estructura completa de order_items
\d order_items
