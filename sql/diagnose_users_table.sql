-- Diagnóstico de la tabla users
-- Ejecuta esto en Supabase SQL Editor

-- 1. Ver estructura de la tabla
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'users' AND table_schema = 'public'
ORDER BY ordinal_position;

-- 2. Ver políticas RLS activas
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE tablename = 'users';

-- 3. Verificar si RLS está habilitado
SELECT tablename, rowsecurity
FROM pg_tables
WHERE tablename = 'users' AND schemaname = 'public';

-- 4. Ver usuarios existentes (verificar si hay duplicados de email)
SELECT id, name, email, role, created_at
FROM public.users
ORDER BY created_at DESC
LIMIT 10;
