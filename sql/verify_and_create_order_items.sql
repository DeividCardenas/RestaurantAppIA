-- Verificar si la tabla order_items existe
SELECT EXISTS (
    SELECT FROM information_schema.tables 
    WHERE table_schema = 'public' 
    AND table_name = 'order_items'
) as table_exists;

-- Si no existe, crearla
CREATE TABLE IF NOT EXISTS public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID,
    dish_id UUID NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    notes TEXT,
    status TEXT NOT NULL DEFAULT 'pendiente' 
        CHECK (status IN ('pendiente', 'en preparación', 'listo', 'entregado', 'pagado')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    created_by UUID,
    CONSTRAINT order_items_dish_fk FOREIGN KEY (dish_id) REFERENCES public.dishes(id) ON DELETE CASCADE
);

-- Crear índices
CREATE INDEX IF NOT EXISTS idx_order_items_dish_id ON public.order_items(dish_id);
CREATE INDEX IF NOT EXISTS idx_order_items_status ON public.order_items(status);
CREATE INDEX IF NOT EXISTS idx_order_items_created_by ON public.order_items(created_by);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON public.order_items(order_id);

-- Habilitar RLS
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

-- Crear políticas
DROP POLICY IF EXISTS "Anyone can read order items" ON public.order_items;
DROP POLICY IF EXISTS "Authenticated users can insert order items" ON public.order_items;
DROP POLICY IF EXISTS "Authenticated users can update order items" ON public.order_items;
DROP POLICY IF EXISTS "Authenticated users can delete order items" ON public.order_items;

CREATE POLICY "Anyone can read order items"
ON public.order_items FOR SELECT USING (true);

CREATE POLICY "Authenticated users can insert order items"
ON public.order_items FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Authenticated users can update order items"
ON public.order_items FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Authenticated users can delete order items"
ON public.order_items FOR DELETE TO authenticated USING (true);

-- Verificar la tabla
SELECT * FROM public.order_items LIMIT 1;
