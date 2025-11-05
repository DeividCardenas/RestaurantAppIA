-- Habilitar RLS y crear políticas para todas las tablas

-- ========================================
-- PRIMERO: Crear tabla reservation si no existe
-- ========================================
CREATE TABLE IF NOT EXISTS public.reservation (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    table_id UUID NOT NULL REFERENCES public.tables(id) ON DELETE CASCADE,
    customer_name TEXT NOT NULL,
    reserved_at TIMESTAMP WITH TIME ZONE NOT NULL,
    party_size INTEGER NOT NULL CHECK (party_size > 0),
    status TEXT NOT NULL DEFAULT 'confirmada' CHECK (status IN ('confirmada', 'cancelada', 'completada')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Índices para reservation
CREATE INDEX IF NOT EXISTS idx_reservation_table_id ON public.reservation(table_id);
CREATE INDEX IF NOT EXISTS idx_reservation_reserved_at ON public.reservation(reserved_at);
CREATE INDEX IF NOT EXISTS idx_reservation_status ON public.reservation(status);

-- ========================================
-- TABLA: tables
-- ========================================
ALTER TABLE public.tables ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer las mesas
CREATE POLICY "Anyone can read tables"
ON public.tables
FOR SELECT
USING (true);

-- Política: Usuarios autenticados pueden crear mesas
CREATE POLICY "Authenticated users can insert tables"
ON public.tables
FOR INSERT
TO authenticated
WITH CHECK (true);

-- Política: Usuarios autenticados pueden actualizar mesas
CREATE POLICY "Authenticated users can update tables"
ON public.tables
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- Política: Usuarios autenticados pueden eliminar mesas
CREATE POLICY "Authenticated users can delete tables"
ON public.tables
FOR DELETE
TO authenticated
USING (true);

-- ========================================
-- TABLA: reservation
-- ========================================
ALTER TABLE public.reservation ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer las reservaciones
CREATE POLICY "Anyone can read reservations"
ON public.reservation
FOR SELECT
USING (true);

-- Política: Usuarios autenticados pueden crear reservaciones
CREATE POLICY "Authenticated users can insert reservations"
ON public.reservation
FOR INSERT
TO authenticated
WITH CHECK (true);

-- Política: Usuarios autenticados pueden actualizar reservaciones
CREATE POLICY "Authenticated users can update reservations"
ON public.reservation
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- Política: Usuarios autenticados pueden eliminar reservaciones
CREATE POLICY "Authenticated users can delete reservations"
ON public.reservation
FOR DELETE
TO authenticated
USING (true);

-- ========================================
-- TABLA: order_items
-- ========================================
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

-- Política: Todos pueden leer las órdenes
CREATE POLICY "Anyone can read order items"
ON public.order_items
FOR SELECT
USING (true);

-- Política: Usuarios autenticados pueden crear órdenes
CREATE POLICY "Authenticated users can insert order items"
ON public.order_items
FOR INSERT
TO authenticated
WITH CHECK (true);

-- Política: Usuarios autenticados pueden actualizar órdenes
CREATE POLICY "Authenticated users can update order items"
ON public.order_items
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- Política: Usuarios autenticados pueden eliminar órdenes
CREATE POLICY "Authenticated users can delete order items"
ON public.order_items
FOR DELETE
TO authenticated
USING (true);

-- ========================================
-- OTRAS TABLAS (si existen)
-- ========================================

-- Tabla: dishes
DO $$ 
BEGIN
    IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'dishes') THEN
        ALTER TABLE public.dishes ENABLE ROW LEVEL SECURITY;
        
        -- Eliminar políticas existentes si existen
        DROP POLICY IF EXISTS "Anyone can read dishes" ON public.dishes;
        DROP POLICY IF EXISTS "Authenticated users can modify dishes" ON public.dishes;
        
        -- Crear políticas nuevas
        CREATE POLICY "Anyone can read dishes"
        ON public.dishes FOR SELECT USING (true);
        
        CREATE POLICY "Authenticated users can modify dishes"
        ON public.dishes FOR ALL TO authenticated USING (true) WITH CHECK (true);
    END IF;
END $$;

-- Tabla: recipes
DO $$ 
BEGIN
    IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'recipes') THEN
        ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
        
        DROP POLICY IF EXISTS "Anyone can read recipes" ON public.recipes;
        DROP POLICY IF EXISTS "Authenticated users can modify recipes" ON public.recipes;
        
        CREATE POLICY "Anyone can read recipes"
        ON public.recipes FOR SELECT USING (true);
        
        CREATE POLICY "Authenticated users can modify recipes"
        ON public.recipes FOR ALL TO authenticated USING (true) WITH CHECK (true);
    END IF;
END $$;

-- Tabla: inventory
DO $$ 
BEGIN
    IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'inventory') THEN
        ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
        
        DROP POLICY IF EXISTS "Anyone can read inventory" ON public.inventory;
        DROP POLICY IF EXISTS "Authenticated users can modify inventory" ON public.inventory;
        
        CREATE POLICY "Anyone can read inventory"
        ON public.inventory FOR SELECT USING (true);
        
        CREATE POLICY "Authenticated users can modify inventory"
        ON public.inventory FOR ALL TO authenticated USING (true) WITH CHECK (true);
    END IF;
END $$;

-- Tabla: users
DO $$ 
BEGIN
    IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'users') THEN
        ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
        
        DROP POLICY IF EXISTS "Anyone can read users" ON public.users;
        DROP POLICY IF EXISTS "Authenticated users can modify users" ON public.users;
        
        CREATE POLICY "Anyone can read users"
        ON public.users FOR SELECT USING (true);
        
        CREATE POLICY "Authenticated users can modify users"
        ON public.users FOR ALL TO authenticated USING (true) WITH CHECK (true);
    END IF;
END $$;
