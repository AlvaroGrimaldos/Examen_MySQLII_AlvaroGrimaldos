-- EVENTOS

-- 1. reporte de ventas mensual
create event ReporteVentasMensual
on schedule every 1 month
starts '2025-09-01 00:00:00'
do
insert into ReporteVentas (Mes, Anio, TotalVentas, TotalCanciones)
select month(I.InvoiceDate), year(I.InvoiceDate),
       sum(IL.UnitPrice * IL.Quantity),
       sum(IL.Quantity)
from Invoice I
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
where month(I.InvoiceDate) = month(date_sub(curdate(), interval 1 month))
  and year(I.InvoiceDate) = year(date_sub(curdate(), interval 1 month))
group by year(I.InvoiceDate), month(I.InvoiceDate);

-- 2. actualizar saldos de cliente al final de cada mes
create event ActualizarSaldosCliente
on schedule every 1 month
starts '2025-09-01 23:59:59'
do
update Customer C
set C.Saldo = (
    select coalesce(sum(I.Total), 0)
    from Invoice I
    where I.CustomerId = C.CustomerId
      and month(I.InvoiceDate) = month(date_sub(curdate(), interval 1 month))
      and year(I.InvoiceDate) = year(date_sub(curdate(), interval 1 month))
);

-- 3. alerta de álbum no vendido en el último año
create event AlertaAlbumNoVendidoAnual
on schedule every 1 year
starts '2025-12-31 23:59:59'
do
insert into AlertasAlbum (AlbumId, FechaAlerta, Mensaje)
select A.AlbumId, curdate(), concat('El álbum "', A.Title, '" no ha registrado ventas en el último año')
from Album A
where A.AlbumId not in (
    select distinct T.AlbumId
    from Track T
    join InvoiceLine IL on T.TrackId = IL.TrackId
    join Invoice I on IL.InvoiceId = I.InvoiceId
    where I.InvoiceDate >= date_sub(curdate(), interval 1 year)
);

-- 4. limpiar registros de auditoría cada seis meses
create event LimpiarAuditoriaCada6Meses
on schedule every 6 month
starts '2025-12-31 23:59:59'
do
delete from Auditoria
where FechaRegistro < date_sub(curdate(), interval 1 year);

-- 5. actualizar lista de géneros populares al final de cada mes
create event ActualizarListaDeGenerosPopulares
on schedule every 1 month
starts '2025-09-01 23:59:59'
do
insert into GenerosPopulares (Mes, Anio, Genero, TotalVentas)
select month(I.InvoiceDate), year(I.InvoiceDate), G.Name, sum(IL.Quantity)
from Invoice I
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
where month(I.InvoiceDate) = month(date_sub(curdate(), interval 1 month))
  and year(I.InvoiceDate) = year(date_sub(curdate(), interval 1 month))
group by G.Name
order by TotalVentas desc;