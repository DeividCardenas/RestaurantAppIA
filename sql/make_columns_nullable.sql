-- Fix: Make ingredient_name nullable so trigger won't fail when it's not provided

-- 1. Make ingredient_name column NULLABLE (remove NOT NULL constraint)
ALTER TABLE IF EXISTS public.stock_movements
ALTER COLUMN ingredient_name DROP NOT NULL;

-- 2. Alternative: If you want to keep the constraint, set a default value
-- ALTER TABLE IF EXISTS public.stock_movements
-- ALTER COLUMN ingredient_name SET DEFAULT 'Unknown Ingredient';

-- 3. Make movement_type nullable too (in case trigger doesn't provide it)
ALTER TABLE IF EXISTS public.stock_movements
ALTER COLUMN movement_type DROP NOT NULL;

-- 4. Make quantity_moved nullable 
ALTER TABLE IF EXISTS public.stock_movements
ALTER COLUMN quantity_moved DROP NOT NULL;

-- Verify the changes
-- SELECT column_name, is_nullable, data_type 
-- FROM information_schema.columns 
-- WHERE table_name = 'stock_movements' 
-- ORDER BY ordinal_position;
