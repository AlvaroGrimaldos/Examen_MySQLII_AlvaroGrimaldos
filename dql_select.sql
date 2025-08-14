-- CONSULTAS

-- 1. Encuentra el empleado que ha generaado mayor cantidad de ventas en el ultimo trimestre
select e.FirstName, e.LastName, count(c.SupportRepId) as 'Ventas_Totales'
from Employee e 
join Customer c on c.SupportRepId = e.EmployeeId
join Invoice i on i.CustomerId = c.CustomerId 
where i.InvoiceDate > '2025-09-01 00:00:00' and i.InvoiceDate < '2025-12-31 00:00:00' 
group by c.SupportRepId
order by 'Ventas_Totales' DESC 
limit 1;

-- 2. Lista los 5 artistas con mas canciones vendidas en el ultimo año.
select a.Name, count(il.TrackId) as 'Ventas'
from Artist a 
join Album a2 on a2.ArtistId = a.ArtistId 
join Track t on t.AlbumId = a2.AlbumId
join InvoiceLine il on il.TrackId = t.TrackId 
join Invoice i on i.InvoiceId = il.InvoiceId 
where i.InvoiceDate > '2025-01-01 00:00:00' and i.InvoiceDate < '2025-12-31 00:00:00'
group by il.TrackId, a2.ArtistId 
order by 'Ventas' DESC
limit 5;

-- 3. total de ventas y cantidad de canciones vendidas por país
select C.Country,
       sum(IL.UnitPrice * IL.Quantity) as total_ventas,
       sum(IL.Quantity) as canciones_vendidas
from Invoice I
join Customer C on I.CustomerId = C.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
group by C.Country;

-- 4. número total de clientes que realizaron compras por cada género en un mes específico
select G.Name as genero,
       count(distinct C.CustomerId) as clientes
from Invoice I
join Customer C on I.CustomerId = C.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
where month(I.InvoiceDate) = 5 and year(I.InvoiceDate) = 2024
group by G.Name;

-- 5. clientes que han comprado todas las canciones de un mismo álbum
select distinct C.CustomerId, C.FirstName, C.LastName, A.AlbumId, A.Title
from Customer C
join Invoice I on C.CustomerId = I.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Album A on T.AlbumId = A.AlbumId
group by C.CustomerId, A.AlbumId
having count(distinct T.TrackId) = (
    select count(*) from Track where AlbumId = A.AlbumId
);

-- 6. tres países con mayores ventas durante el último semestre
select C.Country, sum(IL.UnitPrice * IL.Quantity) as total_ventas
from Invoice I
join Customer C on I.CustomerId = C.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
where I.InvoiceDate >= date_sub(curdate(), interval 6 month)
group by C.Country
order by total_ventas desc
limit 3;

-- 7. cinco géneros menos vendidos en el último año
select G.Name, sum(IL.Quantity) as canciones_vendidas
from Invoice I
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
where I.InvoiceDate >= date_sub(curdate(), interval 1 year)
group by G.Name
order by canciones_vendidas asc
limit 5;

-- 8. cinco empleados que realizaron más ventas de rock
select E.EmployeeId, E.FirstName, E.LastName, sum(IL.UnitPrice * IL.Quantity) as total_ventas
from Employee E
join Customer C on E.EmployeeId = C.SupportRepId
join Invoice I on C.CustomerId = I.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
where G.Name = 'Rock'
group by E.EmployeeId
order by total_ventas desc
limit 5;

-- 9. clientes con más compras recurrentes
select C.CustomerId, C.FirstName, C.LastName, count(I.InvoiceId) as compras
from Customer C
join Invoice I on C.CustomerId = I.CustomerId
group by C.CustomerId
order by compras desc;

-- 10. precio promedio de venta por género
select G.Name, avg(IL.UnitPrice) as precio_promedio
from InvoiceLine IL
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
group by G.Name;

-- 11. cinco canciones más largas vendidas en el último año
select T.Name, T.Milliseconds/60000 as minutos
from Invoice I
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
where I.InvoiceDate >= date_sub(curdate(), interval 1 year)
order by T.Milliseconds desc
limit 5;

-- 12. clientes que compraron más canciones de jazz
select C.CustomerId, C.FirstName, C.LastName, count(IL.TrackId) as canciones_jazz
from Customer C
join Invoice I on C.CustomerId = I.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
where G.Name = 'Jazz'
group by C.CustomerId
order by canciones_jazz desc;

-- 13. cantidad total de minutos comprados por cada cliente en el último mes
select C.CustomerId, C.FirstName, C.LastName,
       sum(T.Milliseconds)/60000 as minutos_totales
from Customer C
join Invoice I on C.CustomerId = I.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
where I.InvoiceDate >= date_sub(curdate(), interval 1 month)
group by C.CustomerId;

-- 14. número de ventas diarias de canciones en cada mes del último trimestre
select date(I.InvoiceDate) as fecha,
       month(I.InvoiceDate) as mes,
       count(IL.InvoiceLineId) as ventas
from Invoice I
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
where I.InvoiceDate >= date_sub(curdate(), interval 3 month)
group by fecha, mes
order by fecha;

-- 15. total de ventas por cada vendedor en el último semestre
select E.EmployeeId, E.FirstName, E.LastName,
       sum(IL.UnitPrice * IL.Quantity) as total_ventas
from Employee E
join Customer C on E.EmployeeId = C.SupportRepId
join Invoice I on C.CustomerId = I.CustomerId
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
where I.InvoiceDate >= date_sub(curdate(), interval 6 month)
group by E.EmployeeId;

-- 16. cliente que ha realizado la compra más cara en el último año
select C.CustomerId, C.FirstName, C.LastName,
       max(I.Total) as compra_mas_cara
from Customer C
join Invoice I on C.CustomerId = I.CustomerId
where I.InvoiceDate >= date_sub(curdate(), interval 1 year)
group by C.CustomerId
order by compra_mas_cara desc
limit 1;

-- 17. cinco álbumes con más canciones vendidas en los últimos tres meses
select A.AlbumId, A.Title, sum(IL.Quantity) as canciones_vendidas
from Album A
join Track T on A.AlbumId = T.AlbumId
join InvoiceLine IL on T.TrackId = IL.TrackId
join Invoice I on IL.InvoiceId = I.InvoiceId
where I.InvoiceDate >= date_sub(curdate(), interval 3 month)
group by A.AlbumId
order by canciones_vendidas desc
limit 5;

-- 18. cantidad de canciones vendidas por cada género en el último mes
select G.Name, sum(IL.Quantity) as canciones_vendidas
from Invoice I
join InvoiceLine IL on I.InvoiceId = IL.InvoiceId
join Track T on IL.TrackId = T.TrackId
join Genre G on T.GenreId = G.GenreId
where I.InvoiceDate >= date_sub(curdate(), interval 1 month)
group by G.Name;

-- 19. clientes que no han comprado nada en el último año
select C.CustomerId, C.FirstName, C.LastName
from Customer C
left join Invoice I on C.CustomerId = I.CustomerId
   and I.InvoiceDate >= date_sub(curdate(), interval 1 year)
where I.InvoiceId is null;