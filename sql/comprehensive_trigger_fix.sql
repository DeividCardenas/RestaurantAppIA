-- ============================================================
-- COMPREHENSIVE FIX: Remove trigger that's causing issues
-- ============================================================

-- Step 1: First, let's check and DROP any triggers on order_items
DROP TRIGGER IF EXISTS "trigger_create_stock_movement_on_order" ON public.order_items;
DROP TRIGGER IF EXISTS "trigger_stock_movement" ON public.order_items;
DROP TRIGGER IF EXISTS "order_items_trigger" ON public.order_items;

-- Step 2: Let's also check for functions that might be causing issues
DROP FUNCTION IF EXISTS public.create_stock_movement() CASCADE;
DROP FUNCTION IF EXISTS public.on_order_created() CASCADE;

-- Step 3: Recreate stock_movements table with ALL necessary columns
-- (Keeping old data if needed, or starting fresh)
ALTER TABLE IF EXISTS public.stock_movements DISABLE TRIGGER ALL;

-- Add ALL missing columns that a trigger might expect:
ALTER TABLE IF EXISTS public.stock_movements
ADD COLUMN IF NOT EXISTS ingredient_id UUID,
ADD COLUMN IF NOT EXISTS quantity INTEGER,
ADD COLUMN IF NOT EXISTS order_item_id UUID,
ADD COLUMN IF NOT EXISTS dish_id UUID;

-- Re-enable triggers
ALTER TABLE IF EXISTS public.stock_movements ENABLE TRIGGER ALL;

-- Step 4: Make sure order_items also has all necessary columns
ALTER TABLE IF EXISTS public.order_items DISABLE TRIGGER ALL;

ALTER TABLE IF EXISTS public.order_items
ADD COLUMN IF NOT EXISTS ingredient_id UUID;

ALTER TABLE IF EXISTS public.order_items ENABLE TRIGGER ALL;

-- ============================================================
-- VERIFY: Check what columns exist in each table
-- ============================================================
-- Uncomment these to verify:
-- SELECT column_name, data_type FROM information_schema.columns 
-- WHERE table_name = 'stock_movements' ORDER BY ordinal_position;

-- SELECT column_name, data_type FROM information_schema.columns 
-- WHERE table_name = 'order_items' ORDER BY ordinal_position;

-- ============================================================
-- Step 5: List all triggers (to see if there are still problems)
-- ============================================================
-- SELECT trigger_name, event_object_table 
-- FROM information_schema.triggers 
-- WHERE event_object_schema = 'public' 
-- AND event_object_table IN ('order_items', 'stock_movements');
