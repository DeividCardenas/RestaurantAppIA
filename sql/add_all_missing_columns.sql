-- Add all missing columns that the trigger expects

-- 1. Add quantity column (the trigger expects this, not quantity_moved)
ALTER TABLE IF EXISTS public.stock_movements
ADD COLUMN IF NOT EXISTS quantity INTEGER;

-- 2. Add order_item_id column (might be needed by trigger)
ALTER TABLE IF EXISTS public.stock_movements
ADD COLUMN IF NOT EXISTS order_item_id UUID;

-- 3. Add dish_id column (might be needed by trigger)
ALTER TABLE IF EXISTS public.stock_movements
ADD COLUMN IF NOT EXISTS dish_id UUID;

-- 4. Add created_by column (might be needed)
ALTER TABLE IF EXISTS public.stock_movements
ADD COLUMN IF NOT EXISTS created_by UUID;

-- Verify columns exist now
-- SELECT column_name, data_type FROM information_schema.columns 
-- WHERE table_name = 'stock_movements' ORDER BY ordinal_position;
