-- SOLUCIÓN: Permitir INSERT en tabla users durante registro
-- Ejecuta esto en Supabase SQL Editor

-- 1. Eliminar políticas RLS existentes que puedan estar bloqueando
DROP POLICY IF EXISTS "Users can insert their own profile" ON public.users;
DROP POLICY IF EXISTS "Users can view their own profile" ON public.users;
DROP POLICY IF EXISTS "Users can update their own profile" ON public.users;

-- 2. Crear política para permitir INSERT durante el registro
-- Cualquier usuario autenticado puede insertar su propio perfil
CREATE POLICY "Enable insert for authenticated users during registration"
ON public.users
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);

-- 3. Crear política para SELECT (ver su propio perfil)
CREATE POLICY "Enable read access for users to their own data"
ON public.users
FOR SELECT
TO authenticated
USING (auth.uid() = id);

-- 4. Crear política para UPDATE (actualizar su propio perfil)
CREATE POLICY "Enable update for users based on id"
ON public.users
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- 5. Permitir que gerentes vean todos los perfiles
CREATE POLICY "Managers can view all profiles"
ON public.users
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid() AND role = 'gerente'
  )
);

-- 6. Permitir que gerentes actualicen perfiles
CREATE POLICY "Managers can update all profiles"
ON public.users
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid() AND role = 'gerente'
  )
);

-- 7. Permitir que gerentes eliminen usuarios
CREATE POLICY "Managers can delete users"
ON public.users
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid() AND role = 'gerente'
  )
);

-- Verificar políticas creadas
SELECT policyname, cmd, qual, with_check
FROM pg_policies
WHERE tablename = 'users';
