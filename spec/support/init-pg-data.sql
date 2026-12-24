CREATE EXTENSION IF NOT EXISTS postgis;

create table departments(
  id serial primary key,
  name varchar(128) not null,
  location varchar(128) not null,
  "mixedCase" varchar(128)
);

create table employees(
  id serial primary key,
  name varchar(128) not null,
  job varchar(128) not null,
  manager_id int null,
  hire_date date not null,
  salary bigint not null,
  department_id int not null,
  is_remote boolean default false,
  skills text[]
);

insert into departments(name, location) values ('tech', 'Guangzhou');
insert into departments(name, location) values ('finance', 'Beijing');

insert into employees(name, job, manager_id, hire_date, salary, department_id, skills)
values ('vince', 'engineer', null, '2018-01-01', 100, 1, '{"crystal", "sql", "ruby"}');
insert into employees(name, job, manager_id, hire_date, salary, department_id, skills)
values ('marry', 'trainee', 1, '2019-01-01', 50, 1, '{"python"}');

insert into employees(name, job, manager_id, hire_date, salary, department_id, skills)
values ('tom', 'director', null, '2018-01-01', 200, 2, '{"management", "accounting"}');
insert into employees(name, job, manager_id, hire_date, salary, department_id, is_remote, skills)
values ('penny', 'assistant', 3, '2019-01-01', 100, 2, true, '{"excel", "scheduling"}');

create table airports(
  id serial primary key,
  code varchar(8) not null unique,
  name varchar(128) not null,
  city varchar(128) not null,
  country varchar(128) not null
);

create table airport_locations(
  airport_id int primary key references airports(id),
  location geometry(Point, 4326) not null
);

create index airport_locations_location_idx
  on airport_locations using gist (location);

create table aircrafts(
  id serial primary key,
  tail_number varchar(16) not null,
  model varchar(64) not null,
  seat_capacity int not null
);

create type flight_status as enum ('scheduled', 'delayed', 'cancelled');

create table flights(
  id serial primary key,
  flight_number varchar(16) not null,
  aircraft_id int not null,
  depart_airport_id int not null,
  arrive_airport_id int not null,
  depart_time timestamp not null,
  arrive_time timestamp not null,
  status flight_status default 'scheduled'
);

create table passengers(
  id serial primary key,
  first_name varchar(128) not null,
  last_name varchar(128) not null,
  email varchar(255) not null,
  birth_date date not null,
  preferences jsonb
);

create table bookings(
  id serial primary key,
  passenger_id int not null,
  booked_at timestamp not null,
  total_amount double precision not null,
  status varchar(16) not null
);

create table booking_flights(
  id serial primary key,
  booking_id int not null,
  flight_id int not null,
  seat varchar(6) null,
  service_class varchar(16) not null,
  price double precision not null
);

create table tickets(
  id serial primary key,
  booking_id int not null,
  passenger_id int not null,
  issued_at timestamp not null,
  uuid uuid not null,
  status varchar(16) not null,
  is_refundable boolean default true
);

insert into airports(code, name, city, country)
values ('SFO', 'San Francisco International', 'San Francisco', 'USA');
insert into airports(code, name, city, country)
values ('LAX', 'Los Angeles International', 'Los Angeles', 'USA');
insert into airports(code, name, city, country)
values ('NRT', 'Narita International', 'Tokyo', 'Japan');

insert into aircrafts(tail_number, model, seat_capacity)
values ('N101FX', 'Airbus A320', 180);
insert into aircrafts(tail_number, model, seat_capacity)
values ('N202FX', 'Boeing 737-800', 160);
insert into aircrafts(tail_number, model, seat_capacity)
values ('N303FX', 'Boeing 787-9', 290);

insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX100', 1, 1, 2, '2024-04-01 08:30:00', '2024-04-01 10:05:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX200', 2, 2, 3, '2024-04-02 13:15:00', '2024-04-03 17:45:00', 'delayed');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX300', 3, 3, 1, '2024-04-05 09:50:00', '2024-04-05 16:25:00', 'scheduled');

insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Avery', 'Nguyen', 'avery.nguyen@example.com', '1990-06-15', '{"seat": "window", "meal": "vegetarian", "notifications": true}');
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Lena', 'Ortiz', 'lena.ortiz@example.com', '1985-11-23', '{"seat": "aisle", "meal": "standard", "notifications": false}');
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Miles', 'Patel', 'miles.patel@example.com', '1997-03-04', null);

insert into bookings(passenger_id, booked_at, total_amount, status)
values (1, '2024-03-20 12:00:00', 280.00, 'confirmed');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (2, '2024-03-21 09:30:00', 920.00, 'ticketed');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (3, '2024-03-22 15:45:00', 310.00, 'pending');

insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (1, 1, '12A', 'economy', 280.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (2, 2, '2C', 'business', 920.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (3, 3, null, 'economy', 310.00);

insert into airports(code, name, city, country)
values ('JFK', 'John F. Kennedy International', 'New York', 'USA');
insert into airports(code, name, city, country)
values ('ORD', 'O Hare International', 'Chicago', 'USA');
insert into airports(code, name, city, country)
values ('LHR', 'Heathrow', 'London', 'UK');
insert into airports(code, name, city, country)
values ('CDG', 'Charles de Gaulle', 'Paris', 'France');
insert into airports(code, name, city, country)
values ('SYD', 'Sydney Kingsford Smith', 'Sydney', 'Australia');

insert into airport_locations(airport_id, location)
select airports.id, ST_SetSRID(ST_MakePoint(coords.longitude, coords.latitude), 4326)
from airports
join (
  values
    ('SFO', -122.3790::double precision, 37.6213::double precision),
    ('LAX', -118.4085::double precision, 33.9416::double precision),
    ('NRT', 140.3929::double precision, 35.7720::double precision),
    ('JFK', -73.7781::double precision, 40.6413::double precision),
    ('ORD', -87.9073::double precision, 41.9742::double precision),
    ('LHR', -0.4543::double precision, 51.4700::double precision),
    ('CDG', 2.5500::double precision, 49.0097::double precision),
    ('SYD', 151.1772::double precision, -33.9399::double precision)
) as coords(code, longitude, latitude) using (code);

insert into aircrafts(tail_number, model, seat_capacity)
values ('N404FX', 'Airbus A350', 300);
insert into aircrafts(tail_number, model, seat_capacity)
values ('N505FX', 'Boeing 777-300ER', 350);

insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX110', 1, 4, 1, '2024-04-06 07:10:00', '2024-04-06 10:45:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX120', 2, 1, 4, '2024-04-07 16:20:00', '2024-04-08 00:35:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX130', 2, 5, 2, '2024-04-07 06:00:00', '2024-04-07 08:15:00', 'cancelled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX140', 1, 2, 5, '2024-04-08 18:40:00', '2024-04-08 22:05:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX150', 3, 6, 7, '2024-04-09 09:25:00', '2024-04-09 11:30:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX160', 1, 7, 6, '2024-04-10 14:00:00', '2024-04-10 16:05:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX170', 4, 8, 3, '2024-04-11 21:30:00', '2024-04-12 16:20:00', 'delayed');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX180', 4, 3, 8, '2024-04-13 10:05:00', '2024-04-13 20:10:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX190', 5, 9, 1, '2024-04-14 07:45:00', '2024-04-14 15:30:00', 'scheduled');
insert into flights(flight_number, aircraft_id, depart_airport_id, arrive_airport_id, depart_time, arrive_time, status)
values ('FX195', 5, 1, 9, '2024-04-15 22:15:00', '2024-04-16 06:30:00', 'scheduled');

insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Nora', 'Kim', 'nora.kim@example.com', '1992-02-10', '{"seat": "window", "meal": "kosher", "notifications": true, "loyalty_tier": "gold"}');
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Theo', 'Wright', 'theo.wright@example.com', '1980-09-14', '{"seat": "aisle", "meal": "standard", "notifications": true}');
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Isla', 'Garcia', 'isla.garcia@example.com', '1978-12-03', '{"seat": "window", "meal": "vegan", "notifications": false, "loyalty_tier": "platinum"}');
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Omar', 'Ali', 'omar.ali@example.com', '1995-07-22', '{"seat": "aisle", "meal": "halal", "notifications": true}');
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Sophie', 'Davis', 'sophie.davis@example.com', '1988-05-19', null);
insert into passengers(first_name, last_name, email, birth_date, preferences)
values ('Jun', 'Ito', 'jun.ito@example.com', '1993-01-09', '{"seat": "window", "meal": "standard", "notifications": false, "loyalty_tier": "silver"}');

insert into bookings(passenger_id, booked_at, total_amount, status)
values (4, '2024-03-23 08:05:00', 450.00, 'confirmed');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (5, '2024-03-24 20:40:00', 1200.00, 'ticketed');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (6, '2024-03-25 11:15:00', 650.00, 'cancelled');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (7, '2024-03-26 17:25:00', 310.00, 'confirmed');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (8, '2024-03-27 07:50:00', 980.00, 'pending');
insert into bookings(passenger_id, booked_at, total_amount, status)
values (9, '2024-03-28 13:30:00', 1120.00, 'ticketed');

insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (4, 4, '14F', 'economy', 450.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (5, 5, '3A', 'business', 1200.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (6, 6, null, 'economy', 650.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (7, 7, '7B', 'premium', 310.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (8, 8, '22C', 'economy', 980.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (9, 9, '18D', 'economy', 1120.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (4, 10, '15A', 'economy', 180.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (5, 11, '1D', 'business', 650.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (8, 12, null, 'economy', 420.00);
insert into booking_flights(booking_id, flight_id, seat, service_class, price)
values (9, 13, '20E', 'economy', 500.00);

insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (1, 1, '2024-03-20 12:10:00', gen_random_uuid(), 'issued', true);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (2, 2, '2024-03-21 09:40:00', gen_random_uuid(), 'issued', true);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (3, 3, '2024-03-22 16:05:00', gen_random_uuid(), 'held', true);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (4, 4, '2024-03-23 08:20:00', gen_random_uuid(), 'issued', true);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (5, 5, '2024-03-24 20:55:00', gen_random_uuid(), 'issued', false);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (6, 6, '2024-03-25 11:30:00', gen_random_uuid(), 'voided', false);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (7, 7, '2024-03-26 17:40:00', gen_random_uuid(), 'issued', true);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (8, 8, '2024-03-27 08:05:00', gen_random_uuid(), 'held', true);
insert into tickets(booking_id, passenger_id, issued_at, uuid, status, is_refundable)
values (9, 9, '2024-03-28 13:50:00', gen_random_uuid(), 'issued', false);

create view booking_itineraries as
select
  b.id as booking_id,
  p.id as passenger_id,
  p.first_name,
  p.last_name,
  f.id as flight_id,
  f.flight_number,
  da.code as depart_airport_code,
  aa.code as arrive_airport_code,
  f.depart_time,
  f.arrive_time,
  bf.service_class,
  bf.seat,
  bf.price,
  b.status as booking_status
from bookings b
join passengers p on p.id = b.passenger_id
join booking_flights bf on bf.booking_id = b.id
join flights f on f.id = bf.flight_id
join airports da on da.id = f.depart_airport_id
join airports aa on aa.id = f.arrive_airport_id;

create view flight_details as
select
  f.id as flight_id,
  f.flight_number,
  a.tail_number,
  a.model as aircraft_model,
  a.seat_capacity,
  da.code as depart_code,
  da.name as depart_airport,
  da.city as depart_city,
  aa.code as arrive_code,
  aa.name as arrive_airport,
  aa.city as arrive_city,
  f.depart_time,
  f.arrive_time,
  f.status
from flights f
join aircrafts a on a.id = f.aircraft_id
join airports da on da.id = f.depart_airport_id
join airports aa on aa.id = f.arrive_airport_id;

-- Inventory schema for product management
create schema inventory;

create table inventory.products(
  id serial primary key,
  sku varchar(32) not null unique,
  name varchar(255) not null,
  description text,
  price double precision not null,
  quantity int not null default 0,
  is_active boolean default true,
  created_at timestamp not null default now()
);

insert into inventory.products(sku, name, description, price, quantity)
values ('SKU-001', 'Wireless Mouse', 'Ergonomic wireless mouse with USB receiver', 29.99, 150);
insert into inventory.products(sku, name, description, price, quantity)
values ('SKU-002', 'Mechanical Keyboard', 'RGB mechanical keyboard with Cherry MX switches', 89.99, 75);
insert into inventory.products(sku, name, description, price, quantity, is_active)
values ('SKU-003', 'USB-C Hub', '7-port USB-C hub with HDMI output', 49.99, 0, false);
