CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

--Solo master
-- Tabla: peliculas
CREATE TABLE peliculas (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  titulo VARCHAR(150),
  genero VARCHAR(50),
  precio DECIMAL(5,2),
  disponible BOOLEAN DEFAULT TRUE
);

--Ejemplo de insert para pelicula
--INSERT INTO peliculas (titulo, genero, precio, disponible) VALUES
--('El Padrino', 'Drama', 9.99, TRUE),
--('Titanic', 'Romance', 8.50, TRUE),
--('Inception', 'Ciencia Ficción', 10.00, TRUE),
--('El Señor de los Anillos: La Comunidad del Anillo', 'Fantasía', 12.75, TRUE),
--('Avengers: Endgame', 'Acción', 11.50, TRUE),
--('Joker', 'Drama', 9.25, FALSE),
--('Jurassic Park', 'Aventura', 8.75, TRUE),
--('Matrix', 'Ciencia Ficción', 10.50, TRUE),
--('Gladiador', 'Acción', 9.80, TRUE),
--('Coco', 'Animación', 7.99, TRUE);

--Ejemplo dblink con condicion "on"
--SELECT c.id_cliente, c.nombre, p.producto, p.fecha
--FROM clientes c
--JOIN dblink(
--    'host=192.168.1.50 dbname=pg-trans user=postgres password=tu_clave',
--    'SELECT cliente_id, producto, fecha FROM pedidos'
--) AS p(cliente_id int, producto text, fecha date)
--ON c.id_cliente = p.cliente_id;


--Ejemplo de dblink consulta conjunto a lo loko
--SELECT c.id, c.nombre, p.titulo, p.genero
--FROM clientes c
--cross JOIN dblink(
--   'host=172.25.0.10 dbname=pelicula-db user=postgres password=postgres',
--    'SELECT titulo, genero, precio FROM peliculas'
--) AS p(titulo text, genero text, precio numeric);

--Tabla clientes
CREATE TABLE clientes (
  id CHAR(36) PRIMARY KEY,
  nombre VARCHAR(100),
  cedula VARCHAR(10),
  correo VARCHAR(100)
);
----------------------------------------


-- Tabla alquileres
CREATE TABLE alquileres (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  cliente_id UUID REFERENCES clientes(id) ON DELETE CASCADE,
  pelicula_id UUID REFERENCES peliculas(id) ON DELETE CASCADE,
  fecha_alquiler TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  fecha_devolucion TIMESTAMP
);
--Tabla devoluciones
CREATE TABLE devoluciones (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  alquiler_id UUID REFERENCES alquileres(id) ON DELETE CASCADE,
  fecha_devolucion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  observaciones TEXT
);


