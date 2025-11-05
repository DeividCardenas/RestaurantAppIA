-- Agregar columna table_id a order_items
ALTER TABLE public.order_items 
ADD COLUMN IF NOT EXISTS table_id UUID;

-- Agregar índice para table_id
CREATE INDEX IF NOT EXISTS idx_order_items_table_id ON public.order_items(table_id);

-- Agregar constraint de clave foránea si no existe
ALTER TABLE public.order_items
ADD CONSTRAINT order_items_table_fk FOREIGN KEY (table_id) 
REFERENCES public.tables(id) ON DELETE CASCADE;

-- Verificar la estructura de la tabla
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'order_items'
ORDER BY ordinal_position;
