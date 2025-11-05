-- Crear usuario de Caja (Cajero)
-- Primero crea el usuario en Supabase Authentication con email: cashier@test.com y password de tu elección
-- Luego ejecuta este script

-- Insertar en la tabla users con rol 'caja'
INSERT INTO public.users (id, name, role, phone, created_at)
SELECT 
    id,
    'Cajero Principal',
    'caja',
    '',
    now()
FROM auth.users
WHERE email = 'cashier@test.com'
ON CONFLICT (id) DO UPDATE
SET 
    name = 'Cajero Principal',
    role = 'caja';

-- Verificar el usuario creado
SELECT u.id, u.name, au.email, u.role, u.created_at
FROM public.users u
JOIN auth.users au ON u.id = au.id
WHERE au.email = 'cashier@test.com';
