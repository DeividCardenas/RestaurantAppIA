-- Fix: Add ingredient_id column to stock_movements table
-- This column is referenced by database triggers when creating orders

-- 1. Add ingredient_id column if it doesn't exist
ALTER TABLE IF EXISTS public.stock_movements
ADD COLUMN IF NOT EXISTS ingredient_id UUID;

-- 2. Create a foreign key constraint to ingredients table (if ingredients table exists)
-- Uncomment if you have an ingredients table:
-- ALTER TABLE public.stock_movements
-- ADD CONSTRAINT stock_movements_ingredient_fk 
-- FOREIGN KEY (ingredient_id) REFERENCES public.ingredients(id) ON DELETE SET NULL;

-- 3. Add a comment explaining this column
COMMENT ON COLUMN public.stock_movements.ingredient_id IS 'Reference to ingredient ID - used by triggers when creating orders';

-- 4. Verify the table structure
-- SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'stock_movements' ORDER BY ordinal_position;
