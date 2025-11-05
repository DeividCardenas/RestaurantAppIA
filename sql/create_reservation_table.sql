-- Crear tabla de reservaciones
CREATE TABLE IF NOT EXISTS public.reservation (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    table_id UUID NOT NULL REFERENCES public.dining_table(id) ON DELETE CASCADE,
    customer_name TEXT NOT NULL,
    reserved_at TIMESTAMP WITH TIME ZONE NOT NULL,
    party_size INTEGER NOT NULL CHECK (party_size > 0),
    status TEXT NOT NULL DEFAULT 'confirmada' CHECK (status IN ('confirmada', 'cancelada', 'completada')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Índices para mejorar el rendimiento
CREATE INDEX IF NOT EXISTS idx_reservation_table_id ON public.reservation(table_id);
CREATE INDEX IF NOT EXISTS idx_reservation_reserved_at ON public.reservation(reserved_at);
CREATE INDEX IF NOT EXISTS idx_reservation_status ON public.reservation(status);

-- Comentarios para documentación
COMMENT ON TABLE public.reservation IS 'Reservaciones de mesas del restaurante';
COMMENT ON COLUMN public.reservation.id IS 'Identificador único de la reservación';
COMMENT ON COLUMN public.reservation.table_id IS 'Referencia a la mesa reservada';
COMMENT ON COLUMN public.reservation.customer_name IS 'Nombre del cliente que hizo la reservación';
COMMENT ON COLUMN public.reservation.reserved_at IS 'Fecha y hora de la reservación';
COMMENT ON COLUMN public.reservation.party_size IS 'Número de personas en la reservación';
COMMENT ON COLUMN public.reservation.status IS 'Estado de la reservación: confirmada, cancelada, completada';

-- Insertar datos de ejemplo
INSERT INTO public.reservation (table_id, customer_name, reserved_at, party_size, status)
SELECT 
    dt.id,
    'Cliente ' || dt.code,
    now() + interval '2 hours',
    4,
    'confirmada'
FROM public.dining_table dt
WHERE dt.code = '1'
LIMIT 1;

INSERT INTO public.reservation (table_id, customer_name, reserved_at, party_size, status)
SELECT 
    dt.id,
    'Familia García',
    now() + interval '1 day',
    6,
    'confirmada'
FROM public.dining_table dt
WHERE dt.code = '3'
LIMIT 1;
