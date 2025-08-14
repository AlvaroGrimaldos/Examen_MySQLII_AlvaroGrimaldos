-- FUNCIONES

-- 1. Calcula el gasto total de un cliente en un año especifico
delimiter //
create function TotalGastoCliente(ClienteID int, Anio varchar(5))
returns double(10,2)
deterministic
begin
	declare total double(10,2);
	set total = (select sum(i.Total)
				from Invoice i
				where i.CustomerId = CLienteID and year(i.InvoiceDate) = Anio);
	return total;
end //
delimiter ;

select TotalGastoCliente(5, 2025);

-- 2. Retorna el precio promedio de las canciones de un album
delimiter //
create function PromedioPrecioPorAlbum(AlbumID int)
returns double(10,2)
deterministic 
begin
	declare precio double(10,2);
	set precio = (select sum(t.UnitPrice)
					from Track t 
					where t.AlbumId = AlbumID) / (select count(t2.TrackId)
													from Track t2
													where t2.AlbumId = AlbumID);
	return precio;
end //
delimiter ;

select PromedioPrecioPorAlbum(4);

-- 3. Calcula la duracion total de todas las canciones vendidas de un genero especifico
delimiter //
create function DuracionTotalPorGenero(GeneroID int)
returns int
deterministic
begin 
	declare duracion_total int;
	set duracion_total = (select sum(t.Milliseconds)
							from Track t
							where t.GenreId = GeneroID);
	return duracion_total;
end //
delimiter ;

select DuracionTotalPorGenero(2);

-- 4. Calcula el descuento a aplicar basado en la frecuencia de compra del cliente
delimiter //
create function DescuentoPorFrecuencia(ClienteID int)
returns int 
deterministic 
begin
	declare descuento int;
	if (select count(i.InvoiceId) from Invoice i where i.CustomerId = ClienteID) > 6 then 
		set descuento = 15;
	end if;
	if (select count(i.InvoiceId) from Invoice i where i.CustomerId = ClienteID) < 7 then
		set descuento = 0;
	end if;
	return descuento;
end //
delimiter ;

select DescuentoPorFrecuencia(59);

-- 5. Verifica si un cliente es VIP basandose en sus gastos anuales.
delimiter //
create function VerificarClienteVIP(ClienteID int)
returns varchar(50)
deterministic
begin
	declare mensaje varchar(50);
	if (select sum(i.Total) from Invoice i where i.CustomerId = ClienteID and year(i.InvoiceDate) = '2025') > 15 then
		set mensaje = 'Cliente VIP';
	end if;
	if (select sum(i.Total) from Invoice i where i.CustomerId = ClienteID and year(i.InvoiceDate) = '2025') < 16 then
		set mensaje = 'Cliente no VIP';
	end if;
	return mensaje;
end //
delimiter ;

select VerificarCLienteVIP(6);