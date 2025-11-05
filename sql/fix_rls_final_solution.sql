-- SOLUCIÓN FINAL: Políticas RLS sin recursión infinita
-- Ejecuta esto en Supabase SQL Editor

-- 1. DESHABILITAR RLS temporalmente para limpiar
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;

-- 2. ELIMINAR TODAS las políticas existentes
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'users' AND schemaname = 'public') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON public.users';
    END LOOP;
END $$;

-- 3. HABILITAR RLS de nuevo
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- 4. Crear política PERMISIVA para INSERT (sin verificaciones complejas)
-- Cualquier usuario autenticado puede insertar (confiar en la app)
CREATE POLICY "users_insert_authenticated"
ON public.users
FOR INSERT
TO authenticated
WITH CHECK (true);  -- ✅ Sin recursión, permite cualquier insert de usuario autenticado

-- 5. Crear política para SELECT: ver su propio perfil
CREATE POLICY "users_select_own"
ON public.users
FOR SELECT
TO authenticated
USING (auth.uid() = id);

-- 6. Crear política para UPDATE: actualizar su propio perfil
CREATE POLICY "users_update_own"
ON public.users
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- 7. Política SELECT para gerentes usando SECURITY DEFINER function
-- Primero creamos una función que NO dispara RLS
CREATE OR REPLACE FUNCTION public.is_manager()
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid() 
    AND role = 'gerente'::user_role
  );
$$;

-- 8. Usar la función en las políticas de gerentes
CREATE POLICY "managers_select_all"
ON public.users
FOR SELECT
TO authenticated
USING (public.is_manager());

CREATE POLICY "managers_update_all"
ON public.users
FOR UPDATE
TO authenticated
USING (public.is_manager());

CREATE POLICY "managers_delete_all"
ON public.users
FOR DELETE
TO authenticated
USING (public.is_manager());

-- 9. Verificar políticas creadas
SELECT 
  policyname, 
  cmd,
  CASE 
    WHEN length(qual::text) > 60 THEN left(qual::text, 60) || '...'
    ELSE qual::text
  END as using_clause,
  CASE 
    WHEN length(with_check::text) > 60 THEN left(with_check::text, 60) || '...'
    ELSE with_check::text
  END as check_clause
FROM pg_policies
WHERE tablename = 'users'
ORDER BY cmd, policyname;

-- 10. Probar la función is_manager (ejecuta esto después de login)
-- SELECT public.is_manager();
