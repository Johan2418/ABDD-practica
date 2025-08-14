CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Tabla: peliculas
CREATE TABLE peliculas (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  titulo VARCHAR(150),
  genero VARCHAR(50),
  precio DECIMAL(5,2),
  disponible BOOLEAN DEFAULT TRUE
);

--Tabla clientes
CREATE TABLE clientes (
  id CHAR(36) PRIMARY KEY,
  nombre VARCHAR(100),
  cedula VARCHAR(10),
  correo VARCHAR(100)
);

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

--Tabla empleados
CREATE TABLE empleados (
  id CHAR(36) PRIMARY KEY,
  nombre VARCHAR(100),
  cedula VARCHAR(10),
  correo VARCHAR(100),
  cargo VARCHAR(100)
);

-- Tabla inventario
CREATE TABLE inventario (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pelicula_id UUID REFERENCES peliculas(id) ON DELETE CASCADE,
  copiasDisponible VARCHAR(10),
  copiasTotales VARCHAR(10)
);
