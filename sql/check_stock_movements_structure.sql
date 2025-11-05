-- Verificar la estructura de la tabla stock_movements existente
SELECT column_name, data_type, is_nullable
FROM information_schema.columns 
WHERE table_schema = 'public' AND table_name = 'stock_movements'
ORDER BY ordinal_position;
