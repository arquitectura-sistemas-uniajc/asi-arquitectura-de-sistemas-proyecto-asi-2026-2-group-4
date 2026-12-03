-- Base de datos de ReservaYa: Reserva de canchas y espacios.
-- Se ejecuta solo la primera vez que PostgreSQL arranca con el volumen vacio.

-- Espacios
CREATE TABLE IF NOT EXISTS items (
  id        SERIAL PRIMARY KEY,
  nombre    TEXT NOT NULL,          -- Espacio
  detalle   TEXT NOT NULL,          -- Uso y sede
  categoria TEXT NOT NULL,          -- Deporte
  cantidad  NUMERIC(14,2) NOT NULL CHECK (cantidad >= 0)  -- Turnos libres hoy
);

-- Reservas
CREATE TABLE IF NOT EXISTS registros (
  id      SERIAL PRIMARY KEY,
  item_id INTEGER REFERENCES items(id),
  persona TEXT NOT NULL,            -- Responsable
  monto   NUMERIC(14,2),
  fecha   TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO items (nombre, detalle, categoria, cantidad) VALUES
  ('Cancha sintética 1', 'Fútbol 5 · Sede Sur', 'Fútbol', 8),
  ('Cancha sintética 2', 'Fútbol 5 · Sede Sur', 'Fútbol', 8),
  ('Coliseo cubierto', 'Baloncesto · Sede Norte', 'Baloncesto', 6),
  ('Cancha de voleibol', 'Voleibol playa · Sede Norte', 'Voleibol', 5),
  ('Salón de danzas', 'Ensayos · Sede Centro', 'Cultura', 4);
