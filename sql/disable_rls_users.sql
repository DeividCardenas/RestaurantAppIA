-- SOLUCIÓN TEMPORAL: Deshabilitar RLS en tabla users
-- Ejecuta esto en Supabase SQL Editor si las otras soluciones no funcionan

-- OPCIÓN 1: Deshabilitar RLS completamente (más fácil pero menos seguro)
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;

-- Verificar que RLS está deshabilitado
SELECT tablename, rowsecurity
FROM pg_tables
WHERE tablename = 'users' AND schemaname = 'public';
-- Debería mostrar rowsecurity = false

-- NOTA: Con RLS deshabilitado, cualquier usuario autenticado puede ver/modificar todos los perfiles
-- Esto es aceptable si confías en la lógica de la aplicación para controlar el acceso
-- La autenticación de Supabase aún protege contra acceso no autenticado

-- Si quieres reactivar RLS más tarde (después de solucionar las políticas):
-- ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
