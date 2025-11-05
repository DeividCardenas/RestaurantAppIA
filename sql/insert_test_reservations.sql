-- Insertar reservaciones de prueba
-- Nota: Ejecuta primero SELECT id, number FROM tables; para ver los IDs de tus mesas

-- Insertar 2-3 reservaciones para diferentes mesas
INSERT INTO public.reservation (table_id, customer_name, reserved_at, party_size, status)
SELECT 
    id,
    'Juan Pérez',
    now() + interval '2 hours',
    4,
    'confirmada'
FROM public.tables
WHERE number = 1
LIMIT 1;

INSERT INTO public.reservation (table_id, customer_name, reserved_at, party_size, status)
SELECT 
    id,
    'María García',
    now() + interval '1 day',
    6,
    'confirmada'
FROM public.tables
WHERE number = 2
LIMIT 1;

INSERT INTO public.reservation (table_id, customer_name, reserved_at, party_size, status)
SELECT 
    id,
    'Carlos López',
    now() + interval '3 hours',
    2,
    'confirmada'
FROM public.tables
WHERE number = 2
LIMIT 1;

INSERT INTO public.reservation (table_id, customer_name, reserved_at, party_size, status)
SELECT 
    id,
    'Ana Martínez',
    now() + interval '5 hours',
    8,
    'confirmada'
FROM public.tables
WHERE number = 3
LIMIT 1;

-- Verificar las reservaciones creadas
SELECT 
    r.id,
    r.customer_name,
    r.reserved_at,
    r.party_size,
    r.status,
    t.number as mesa_numero
FROM public.reservation r
JOIN public.tables t ON r.table_id = t.id
ORDER BY r.reserved_at;
