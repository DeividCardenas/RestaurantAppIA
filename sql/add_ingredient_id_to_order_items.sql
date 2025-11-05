-- Add ingredient_id column to order_items if it doesn't exist
-- This is needed because there might be a trigger or function referencing it

ALTER TABLE IF EXISTS public.order_items
ADD COLUMN IF NOT EXISTS ingredient_id UUID;

-- Add a comment explaining this column
COMMENT ON COLUMN public.order_items.ingredient_id IS 'Reference to ingredient (can be null, used for some business logic)';

-- If there are foreign key constraints needed, uncomment:
-- ALTER TABLE public.order_items
-- ADD CONSTRAINT order_items_ingredient_fk FOREIGN KEY (ingredient_id) REFERENCES public.ingredients(id) ON DELETE SET NULL;
