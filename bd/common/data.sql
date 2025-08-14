-- Sucursales

INSERT INTO sucursales (nombre, direccion, ciudad, pais)
VALUES ('Sucursal Central', 'Av. Principal 123', 'Metropolis', 'EE. UU.');

INSERT INTO sucursales (nombre, direccion, ciudad, pais)
VALUES ('Sucursal Norte', 'Calle del Sol 45', 'Gotham', 'Canadá');

SELECT id, nombre FROM sucursales;


-- Clientes
INSERT INTO clientes (nombre, correo, telefono, direccion)
VALUES ('Juan Pérez', 'juan.perez@example.com', '555-1234', 'Calle Luna 10, Apt 2A');

INSERT INTO clientes (nombre, correo, telefono, direccion)
VALUES ('María García', 'maria.garcia@example.com', '555-5678', 'Av. Estrellas 20, Casa B');

SELECT id, nombre FROM clientes;

-- Cuentas

INSERT INTO cuentas (cliente_id, sucursal_id, tipo_cuenta, saldo)
VALUES (
    (SELECT id FROM clientes WHERE nombre = 'Juan Pérez'),      -- ID del cliente
    (SELECT id FROM sucursales WHERE nombre = 'Sucursal Central'), -- ID de la sucursal
    'ahorros',
    1500.75
);

INSERT INTO cuentas (cliente_id, sucursal_id, tipo_cuenta, saldo)
VALUES (
    (SELECT id FROM clientes WHERE nombre = 'María García'),
    (SELECT id FROM sucursales WHERE nombre = 'Sucursal Norte'),
    'corriente',
    5000.00
);

INSERT INTO cuentas (cliente_id, sucursal_id, tipo_cuenta, saldo)
VALUES (
    (SELECT id FROM clientes WHERE nombre = 'Juan Pérez'),
    (SELECT id FROM sucursales WHERE nombre = 'Sucursal Central'),
    'inversion',
    10000.00
);

SELECT id, tipo_cuenta, saldo FROM cuentas;

-- Movimientos
INSERT INTO movimientos (cuenta_id, tipo_movimiento, monto, descripcion)
VALUES (
    (SELECT id FROM cuentas WHERE tipo_cuenta = 'ahorros' AND saldo = 1500.75 LIMIT 1), -- ID de la cuenta
    'deposito',
    200.00,
    'Depósito en efectivo'
);

INSERT INTO movimientos (cuenta_id, tipo_movimiento, monto, descripcion)
VALUES (
    (SELECT id FROM cuentas WHERE tipo_cuenta = 'corriente' AND saldo = 5000.00 LIMIT 1),
    'retiro',
    100.00,
    'Retiro en cajero automático'
);

INSERT INTO movimientos (cuenta_id, tipo_movimiento, monto, descripcion)
VALUES (
    (SELECT id FROM cuentas WHERE tipo_cuenta = 'ahorros' AND saldo = 1500.75 LIMIT 1),
    'transferencia',
    50.00,
    'Transferencia a otra cuenta'
);


select id, tipo_movimiento, monto, descripcion from movimientos;


-- Auditorías
INSERT INTO auditorias (entidad_afectada, id_registro, operacion, usuario, detalles)
VALUES (
    'clientes',
    (SELECT id FROM clientes WHERE nombre = 'Juan Pérez'), -- ID del registro afectado
    'INSERT',
    'admin',
    '{"cambio": "Nuevo cliente registrado", "ip": "192.168.1.10"}'::jsonb
);

INSERT INTO auditorias (entidad_afectada, id_registro, operacion, usuario, detalles)
VALUES (
    'cuentas',
    (SELECT id FROM cuentas WHERE tipo_cuenta = 'ahorros' AND saldo = 1500.75 LIMIT 1),
    'UPDATE',
    'sistema',
    '{"campo": "saldo", "valor_anterior": 1500.75, "valor_nuevo": 1700.75}'::jsonb
);

INSERT INTO auditorias (entidad_afectada, id_registro, operacion, usuario, detalles)
VALUES (
    'movimientos',
    (SELECT id FROM movimientos WHERE tipo_movimiento = 'deposito' AND monto = 200.00 LIMIT 1),
    'INSERT',
    'usuario_app',
    '{"transaccion_id": "XYZ789", "tipo_operacion": "deposito"}'::jsonb
);

SELECT id, entidad_afectada, id_registro, operacion, usuario, detalles FROM auditorias;



---Carga de triggers para master
--Grupos y nodos para las replicaciones entre bds
INSERT INTO sym_node_group (node_group_id, description, create_time, last_update_time)
VALUES 
('postgres', 'Matriz Quito - PostgreSQL', current_timestamp, current_timestamp),
('postgres2', 'Sucursales ( Manta)', current_timestamp, current_timestamp);

INSERT INTO sym_node (node_id, node_group_id, external_id, sync_enabled)
VALUES 
('pg-001', 'postgres', 'pg-001', 1),
('pg-002', 'postgres2', 'pg-002', 1),
('pg-003', 'postgres2', 'pg-003', 1);

--Enlace bidireccional entre las sucursales y la master
INSERT INTO sym_node_group_link (
  source_node_group_id, target_node_group_id, data_event_action,
  is_reversible, use_heartbeat, use_ping, create_time, last_update_time
)
VALUES 
('postgres', 'mysql', 'W', 1, 1, 1, current_timestamp, current_timestamp);

--DREAM ON DREAM ON DREAM ON 🗣️

--Routers de postgres a mysql
INSERT INTO sym_router (router_id, source_node_group_id, target_node_group_id, router_type, create_time, last_update_time)
VALUES 
('peliculas_router', 'postgres', 'mysql', 'default', current_timestamp, current_timestamp);

--Triggers para postgres (3 tristes tigres comen trigo en un trigal)
INSERT INTO sym_trigger (trigger_id, source_table_name, channel_id, sync_on_insert, sync_on_update, sync_on_delete, create_time, last_update_time)
VALUES 
('peliculas_trigger', 'peliculas', 'default', 1, 1, 1, current_timestamp, current_timestamp);

--Asociar los ruter y trigres (Union de Triggers junto a los routers ya creados)
INSERT INTO sym_trigger_router (trigger_id, router_id, enabled, initial_load_order, create_time, last_update_time)
VALUES
('peliculas_trigger', 'peliculas_router', 1, 1, current_timestamp, current_timestamp); 

-----cargar en esclavos

--Grupos para las sucursales
INSERT INTO sym_node_group (node_group_id, description, create_time, last_update_time)
VALUES 
('mysql', 'Sucursales MySQL (GYQ y Manta)', current_timestamp, current_timestamp),
('postgres', 'Matriz Quito - PostgreSQL', current_timestamp, current_timestamp);

--Debe ser distinto entre sucursales para evitar conflictos
INSERT INTO sym_node (node_id, node_group_id, external_id, sync_enabled)
VALUES ('mysql-001', 'mysql', 'mysql-001', 1);


--Routers para Mysql a postgrest
INSERT INTO sym_router (router_id, source_node_group_id, target_node_group_id, router_type, create_time, last_update_time)
VALUES 
('clientes_router', 'mysql', 'postgres', 'default', current_timestamp, current_timestamp),
('alquileres_router', 'mysql', 'postgres', 'default', current_timestamp, current_timestamp),
('devoluciones_router', 'mysql', 'postgres', 'default', current_timestamp, current_timestamp);

--Triggers (o tigres :D) desde Mysql
INSERT INTO sym_trigger (trigger_id, source_table_name, channel_id, sync_on_insert, sync_on_update, sync_on_delete, create_time, last_update_time)
VALUES 
('clientes_trigger', 'clientes', 'default', 1, 1, 1, current_timestamp, current_timestamp),
('alquileres_trigger', 'alquileres', 'default', 1, 1, 1, current_timestamp, current_timestamp),
('devoluciones_trigger', 'devoluciones', 'default', 1, 1, 1, current_timestamp, current_timestamp);

--Cargar la union de los tigres con los ruter (Triggers con Routers)
INSERT INTO sym_trigger_router (trigger_id, router_id, enabled, initial_load_order, create_time, last_update_time)
VALUES 
('clientes_trigger', 'clientes_router', 1, 1, current_timestamp, current_timestamp),
('alquileres_trigger', 'alquileres_router', 1, 1, current_timestamp, current_timestamp),
('devoluciones_trigger', 'devoluciones_router', 1, 1, current_timestamp, current_timestamp);
