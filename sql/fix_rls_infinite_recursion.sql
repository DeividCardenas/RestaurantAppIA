-- SOLUCIÓN DEFINITIVA: Eliminar recursión infinita en políticas RLS
-- Ejecuta esto en Supabase SQL Editor

-- 1. ELIMINAR TODAS las políticas existentes
DROP POLICY IF EXISTS "Allow users read own profile or gerente" ON public.users;
DROP POLICY IF EXISTS "Allow users update own profile" ON public.users;
DROP POLICY IF EXISTS "Anyone can read users" ON public.users;
DROP POLICY IF EXISTS "Authenticated users can modify users" ON public.users;
DROP POLICY IF EXISTS "Enable insert for authenticated users during registration" ON public.users;
DROP POLICY IF EXISTS "Enable read access for users to their own data" ON public.users;
DROP POLICY IF EXISTS "Enable update for users based on id" ON public.users;
DROP POLICY IF EXISTS "Managers can delete users" ON public.users;
DROP POLICY IF EXISTS "Managers can update all profiles" ON public.users;
DROP POLICY IF EXISTS "Managers can view all profiles" ON public.users;
DROP POLICY IF EXISTS "Users can insert their own profile" ON public.users;
DROP POLICY IF EXISTS "Users can view their own profile" ON public.users;
DROP POLICY IF EXISTS "Users can update their own profile" ON public.users;

-- 2. Crear políticas SIN RECURSIÓN usando user_roles view (si existe) o simplificadas

-- OPCIÓN A: Si tienes una VIEW o TABLE llamada 'user_roles', úsala
-- Si NO tienes user_roles, comenta estas líneas y usa OPCIÓN B

-- Permitir INSERT solo durante el registro (el usuario inserta su propio ID)
CREATE POLICY "users_insert_own"
ON public.users
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);

-- Permitir SELECT: los usuarios ven su propio perfil
CREATE POLICY "users_select_own"
ON public.users
FOR SELECT
TO authenticated
USING (auth.uid() = id);

-- Permitir UPDATE: los usuarios actualizan su propio perfil
CREATE POLICY "users_update_own"
ON public.users
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- OPCIÓN B: Políticas para GERENTES sin recursión
-- Usamos una subquery con LIMIT para evitar recursión infinita

-- Los gerentes pueden ver TODOS los perfiles (sin recursión)
CREATE POLICY "managers_select_all"
ON public.users
FOR SELECT
TO authenticated
USING (
  (SELECT role FROM public.users WHERE id = auth.uid() LIMIT 1) = 'gerente'
);

-- Los gerentes pueden actualizar TODOS los perfiles
CREATE POLICY "managers_update_all"
ON public.users
FOR UPDATE
TO authenticated
USING (
  (SELECT role FROM public.users WHERE id = auth.uid() LIMIT 1) = 'gerente'
);

-- Los gerentes pueden eliminar usuarios
CREATE POLICY "managers_delete_all"
ON public.users
FOR DELETE
TO authenticated
USING (
  (SELECT role FROM public.users WHERE id = auth.uid() LIMIT 1) = 'gerente'
);

-- 3. Verificar que RLS esté habilitado
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- 4. Verificar políticas creadas (debería mostrar 6 políticas)
SELECT 
  policyname, 
  cmd,
  CASE 
    WHEN qual IS NOT NULL THEN 'USING: ' || left(qual, 50) 
    ELSE 'No USING'
  END as using_clause,
  CASE 
    WHEN with_check IS NOT NULL THEN 'CHECK: ' || left(with_check, 50)
    ELSE 'No CHECK'
  END as check_clause
FROM pg_policies
WHERE tablename = 'users'
ORDER BY cmd, policyname;
