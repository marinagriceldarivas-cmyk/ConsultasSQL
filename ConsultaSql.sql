-- 1. Agregar un propietario
INSERT INTO owners ( owner_id,first_name, last_name, company_name, email, phone, tax_id, address_line1, city, state, country, postal_code ) VALUES ( 123,'Mariana', 'Rivas', 'ABC S.A.','mariana.rivas@gmail.com','+123456789','TAX-987654','Calle las arboledas 123','Antiguo Cuscatlan','CDMX','El Salvador','02000');

-- 2. Crear alojamiento vinculado
INSERT INTO accommodations ( owner_id, accommodation_type_id, location_id, name, description, max_guests, bedroom_count, bathroom_count, base_price_per_night, currency_code, check_in_time, check_out_time, is_active ) VALUES ( 1, 1, 10, 'Cabaña Alpina con Vista al Lago', 'Hermosa cabaña rústica totalmente equipada con jacuzzi y terraza.', 4, 2, 2, 120.50, 'USD', '15:00:00', '11:00:00', true ) RETURNING accommodation_id;

-- 3. Registrar huésped y reserva
INSERT INTO guests ( guest_id,first_name, last_name, email, phone, date_of_birth, nationality, passport_number, emergency_contact_name, emergency_contact_phone ) VALUES ( 1002,'Santos', 'Mendez', ' Santos.mendez@email.com', '+525551234567', '1990-05-15', 'Mexicana', 'PAS123456789', 'María Mendoza', '+525559876543' ) RETURNING guest_id;
INSERT INTO bookings ( booking_id, guest_id, accommodation_id, room_id, booking_status_id,    check_in_date, check_out_date, adult_count, child_count, subtotal_amount, tax_amount, discount_amount, total_amount,     special_requests, booking_reference, booked_at) VALUES (101, 1, 1, NULL, 1,    '2026-06-05', '2026-06-08', 2, 0,891.50, 316.15, 0.00, 1207.65,    'Huésped solicita cama adicional.', 'BK-2026-XYZ', CURRENT_TIMESTAMP)RETURNING booking_id;

-- 4. Registrar pago
INSERT INTO payments (payment_id,booking_id, payment_date, amount, payment_method, payment_status, transaction_reference, notes ) VALUES ( 102,1, '2026-05-30', 250.00, 'Efectivo', 'Completedo', 'TXN-99887766', 'Pago total de la estadía' ) RETURNING payment_id;

-- 5. Alojamientos activos, filtrar activos
SELECT * FROM accommodations where is_active='true'
-- 6. Seleccionar huéspedes por país	Filtrar por nacionalidad
SELECT * FROM guests where nationality='Italien'

-- 7. 	Seleccione Reservas por fechas	Uso de BETWEEN
SELECT * FROM bookings WHERE check_in_date BETWEEN '2025-05-27' AND '2026-05-16';

-- 8	Actualizar precio Modificar precio
UPDATE rooms SET room_price_per_night = 200 WHERE room_price_per_night >100;


-- 9.	UPDATE	Estado reserva	Actualizar estado
UPDATE bookings SET booking_status_id=2  WHERE booking_status_id=1;

-- 10.	DELETE	Eliminar reseña	DELETE WHERE
DELETE FROM reviews  WHERE review_title LIKE 'Great%';

-- 11.	JOIN	Reservas + huésped	INNER JOIN
SELECT nationality, check_in_date FROM bookings b INNER JOIN guests  g ON(b.guest_id= g.guest_id)

-- 12.	JOIN	Alojamiento completo	INNER JOIN multiple
SELECT  first_name,last_name,review_title,name,description FROM accommodations AS a JOIN reviews AS r ON (a. accommodation_id =r. accommodation_id) JOIN guests AS g ON(r.guest_id=g. guest_id)
-- 13.	JOIN	Pagos + reservas	JOIN combinado

SELECT  p.payment_id,p.amount AS monto_pagado, p.payment_status  AS estado_pago, b.booking_id,b.check_in_date,b.check_out_date, g.first_name || ' ' || g.last_name AS cliente
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN guests g ON b.guest_id = g.guest_id
ORDER BY p.payment_id ASC;

-- 14.	LEFT JOIN	Sin reseñas	Incluye nulls
SELECT  a.accommodation_id, a.name AS alojamiento, r.review_id, r.rating AS calificacion, r.review_text AS comentario
FROM accommodations a LEFT JOIN reviews r ON a.accommodation_id = r.accommodation_id
WHERE r.review_id IS NULL
ORDER BY a.accommodation_id ASC;


-- 15.	LEFT JOIN	Sin reservas	Filtrar null
SELECT 
    a.accommodation_id,
    a.name AS alojamiento, a.accommodation_type_id, b.booking_id, b.check_in_date, b.check_out_date
FROM accommodations a
LEFT JOIN bookings b ON a.accommodation_id = b.accommodation_id
WHERE b.booking_id IS NULL
ORDER BY a.accommodation_id ASC;

-- 16.	AGG	Total ingresos	SUM

SELECT    SUM(amount) AS total_ingresos_global
FROM payments 
WHERE payment_status = 'Refunded';


-- 17.	AGG	Promedio rating	AVG
SELECT a.accommodation_id,a.name AS alojamiento,AVG(r.rating) AS promedio_rating,
    COUNT(r.review_id) AS total_reseñas
FROM accommodations aJ OIN reviews r ON a.accommodation_id = r.accommodation_id
GROUP BY a.accommodation_id, a.name;

-- 18.	AGG	Top alojamientos	COUNT + LIMIT

SELECT a.name AS alojamiento, COUNT(b.booking_id) AS total_reservas 
FROM accommodations a JOIN rooms r ON a.accommodation_id = r.accommodation_id 
JOIN bookings b ON r.room_id = b.room_id GROUP BY a.name 
ORDER BY total_reservas LIMIT 2;

-- 19.	HAVING	Más de 3 reservas	GROUP BY + HAVING
SELECT first_name,count(g.guest_id)
FROM bookings b JOIN guests g ON(b.guest_id= g.guest_id)
group by first_name 
Having count(g.guest_id)>3;

-- 20.	Subconsulta	Alojamiento más caro	Subquery

SELECT r.accommodation_id,name,r.room_price_per_night from rooms r JOIN accommodations a
ON(r.accommodation_id=a.accommodation_id)
Where r.room_price_per_night=(Select max(room_price_per_night) From rooms)
