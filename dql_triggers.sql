-- TRIGGERS

-- 1. Al realizar una venta, actualiza el total de ventas acumuladas por el empleado correspondiente
create table ventas_empleado (
	venta_empleado_id int primary key auto_increment,
	id_venta_empleado int,
	empleado_id int
);

delimiter //
create trigger ActualizarTotalVentasEmpleado
after insert on Invoice
for each row 
begin 
	insert into ventas_empleado (id_venta_empleado, empleado_id) values
		(InvoiceId, (select c.SupportRepld from Customer c where c.CustomerId = CustomerId));
end //
delimiter ;

-- 2. Cada vez que se modifica un cliente, registra el cambio en una tabla de auditoria
create table modificacion_cliente (
	modificacion_cliente_id int primary key auto_increment,
	fecha_cambio datetime default(now()),
	cliente_id int
);

delimiter //
create trigger AuditarActualizarCliente
after update on Customer
for each ROW 
BEGIN 
	insert into modificacion_cliente (cliente_id) values
		(new.CustomerId);
END //
delimiter ;

-- 3. Guarda el historial de cambios en el precio de las canciones
create table cambios_precios (
	cambios_precio_id int primary key auto_increment,
	cancion_id int,
	precio_anterior decimal(10,2),
	precio_nuevo decimal(10,2)
);

delimiter //
create trigger RegistrarHistorialPrecioCancion
after update on Track
for each row 
BEGIN 
	if old.UnitPrice <> new.UnitPrice then
		insert into cambios_precios (cancion_id, precio_anterior, precio_nuevo) values
			(new.TrackId, old.UnitPrice, new.UnitPrice);
	end if;
END //
delimiter ;

-- 4. Registra una notificacion cuando se elimina un registro de venta
create table notificacion_eliminacion_venta (
	notificacion_id int primary key auto_increment,
	fecha_eliminacion datetime default(now()),
	descripcion varchar(50) default('Se elimino venta')
);

delimiter //
create trigger NotificarCancelacionVenta
before delete on Invoice
for each ROW 
BEGIN 
	insert into notificacion_eliminacion_venta () values ();
END //
delimiter ;

-- 5. Evita que un cliente con saldo deudor realice nuevas compras
delimiter //
create trigger RestringirCompraConSaldoDeudor
before insert on Invoice
for each ROW 
BEGIN 
	-- No se de donde sacar el saldo de el cliente
END //
delimiter ;