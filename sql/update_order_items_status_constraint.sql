-- Actualizar el constraint de status en order_items para incluir más estados
-- Primero eliminamos el constraint existente
ALTER TABLE public.order_items 
DROP CONSTRAINT IF EXISTS order_items_status_check;

-- Creamos el nuevo constraint con todos los estados posibles
ALTER TABLE public.order_items 
ADD CONSTRAINT order_items_status_check 
CHECK (status IN ('pendiente', 'en preparación', 'listo', 'entregado', 'pagado'));

-- Verificar el constraint
SELECT conname, pg_get_constraintdef(oid) 
FROM pg_constraint 
WHERE conrelid = 'public.order_items'::regclass 
AND conname = 'order_items_status_check';
