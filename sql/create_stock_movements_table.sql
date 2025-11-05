-- Primero, verificar la estructura actual de stock_movements
-- Ejecuta este comando para ver las columnas:
-- SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'stock_movements';

-- Si la tabla ya existe, DROP y recrear
DROP TABLE IF EXISTS public.stock_movements CASCADE;

-- Crear tabla stock_movements
CREATE TABLE public.stock_movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ingredient_name VARCHAR(255) NOT NULL,
  movement_type VARCHAR(50) NOT NULL CHECK (movement_type IN ('entrada', 'salida')),
  quantity_moved NUMERIC(10, 2) NOT NULL,
  reason TEXT,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Crear índices para mejorar rendimiento
CREATE INDEX idx_stock_movements_created_at ON stock_movements(created_at DESC);
CREATE INDEX idx_stock_movements_ingredient_name ON stock_movements(ingredient_name);
CREATE INDEX idx_stock_movements_movement_type ON stock_movements(movement_type);
CREATE INDEX idx_stock_movements_user_id ON stock_movements(user_id);

-- Habilitar RLS (Row Level Security)
ALTER TABLE stock_movements ENABLE ROW LEVEL SECURITY;

-- Políticas RLS
CREATE POLICY "stock_movements_select_policy" ON stock_movements
  FOR SELECT USING (true);

CREATE POLICY "stock_movements_insert_policy" ON stock_movements
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "stock_movements_update_policy" ON stock_movements
  FOR UPDATE USING (auth.uid() IS NOT NULL) WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "stock_movements_delete_policy" ON stock_movements
  FOR DELETE USING (auth.uid() IS NOT NULL);

-- Insertar algunos datos de prueba
INSERT INTO stock_movements (ingredient_name, movement_type, quantity_moved, reason)
VALUES 
  ('Pollo', 'entrada', 10.0, 'Compra semanal'),
  ('Arroz', 'entrada', 20.0, 'Compra semanal'),
  ('Tomate', 'salida', 5.0, 'Uso en cocina');

