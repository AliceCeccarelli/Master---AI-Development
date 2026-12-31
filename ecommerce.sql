-- QUERY PER LA CREAZIONE E POPOLAMENTO DEL DB + CREAZIONE VISTA DATASET
 create database ecommerce;
 use ecommerce;

-- Creazione delle tabelle

CREATE TABLE prodotto (
    id INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    prezzo DECIMAL(10, 2) NOT NULL
);

CREATE TABLE cliente (
    id INT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE ordini (
    id_prodotto INT,
    id_cliente INT,
    data DATE,
    FOREIGN KEY (id_prodotto) REFERENCES prodotto(id),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id)
);

-- Inserimento dei dati nella tabella 'prodotto'
INSERT INTO prodotto (id, nome, prezzo) VALUES
(1, 'Smartphone', 699.99),
(2, 'Laptop', 1099.99),
(3, 'Auricolari Bluetooth', 49.99),
(4, 'Monitor 4K', 299.99),
(5, 'Mouse Wireless', 19.99),
(6, 'Tastiera Meccanica', 89.99),
(7, 'Tablet', 499.99),
(8, 'Smartwatch', 199.99),
(9, 'Fotocamera DSLR', 799.99),
(10, 'Stampante', 129.99);

-- Inserimento dei dati nella tabella 'cliente'
INSERT INTO cliente (id, email) VALUES
(1, 'mario.rossi@example.com'),
(2, 'luigi.verdi@example.com'),
(3, 'anna.bianchi@example.com'),
(4, 'carla.neri@example.com'),
(5, 'giulia.ferri@example.com');

-- Inserimento dei dati nella tabella 'ordini'
INSERT INTO ordini (id_prodotto, id_cliente, data) VALUES
(1, 1, '2025-01-01'),
(2, 1, '2025-01-02'),
(3, 2, '2025-01-03'),
(4, 3, '2025-01-04'),
(5, 4, '2025-01-05'),
(6, 5, '2025-01-06'),
(7, 1, '2025-01-07'),
(8, 2, '2025-01-08'),
(9, 3, '2025-01-09'),
(10, 4, '2025-01-10'),
(1, 5, '2025-01-11'),
(2, 1, '2025-01-12'),
(3, 2, '2025-01-13'),
(4, 3, '2025-01-14'),
(5, 4, '2025-01-15'),
(6, 5, '2025-01-16'),
(7, 1, '2025-01-17'),
(8, 2, '2025-01-18'),
(9, 3, '2025-01-19'),
(10, 4, '2025-01-20');

-- CREAZIONE DATASET con tutte le informazioni utili a fare le interrogazioni successive
CREATE VIEW dataset AS
SELECT 
    c.id AS id_cliente,
    c.email,
    o.id_prodotto,
    o.data,
    p.nome,
    p.prezzo
FROM cliente c
left JOIN ordini o ON c.id = o.id_cliente
JOIN prodotto p ON o.id_prodotto = p.id;

-- visualizzazione dataset
select * from dataset;


-------------------------------------

-- QUERY CON L'UTILIZZO DEL DATASET

-- ANALISI CLIENTI
-- Calcolare la spesa totale per ogni cliente sommando i prezzi dei prodotti acquistati
select id_cliente, email, sum(prezzo)
from dataset
group by 1,2;

-- Ordinare i clienti in base alla spesa totale e identificare i top spender
select id_cliente, email, sum(prezzo)
from dataset
group by 1,2
order by 3 desc;

-- ANALISI PRODOTTI

-- Determinare il fatturato totale generato da ciascun prodotto
select d.nome, d.prezzo, count(*) numero_ordini, sum(d.prezzo) as fatturato from dataset as d
group by p.nome, p.prezzo;

-- Ordinare i prodotti in base al fatturato totale per identificare i best-seller
select nome, prezzo, count(*) numero_ordini, sum(prezzo) as fatturato from dataset
group by p.nome, p.prezzo
order by fatturato desc;

-- ANALISI TEMPORALE

-- Aggregare i dati delle vendite per giorno della settimana
select count(*) numero_ordini, date_format((data), '%W') as giorno_settimana
from dataset 
group by weekday(data), giorno_settimana
order by weekday(data);

-- Calcolare il fatturato medio giornaliero e individuare i giorni con la media più alta
#il date format lo uso per estrarre il giorno della settimana come stringa
#il weekday lo uso per prendere il numero per raggruppare in base al giorno

select date_format((data), '%W') as giorno_settimana, avg(prezzo) as fatturato_medio
from dataset
group by weekday(data), giorno_settimana
order by fatturato_medio desc;

-- ANALISI ORDINI
-- Calcolare il numero di prodotti per ciascun ordine
select id_cliente, data, count(*) numero_prodotti
from dataset
group by id_cliente, data;

-- Determinare la media e la distribuzione del numero di prodotti per ordine
select numero_prodotti, count(*) numero_ordini
from
	(select id_cliente, data, count(*) numero_prodotti
	from dataset
	group by id_cliente, data) as prodotti_ordine
group by numero_prodotti;

select avg(numero_prodotti)
from
	(select id_cliente, data, count(*) numero_prodotti
	from dataset
	group by id_cliente, data) as prodotti_ordine;


----------------------------------

-- QUERY SENZA L'USO DEL DATASET (inizialmente avevo creato il dataset ma non lo stavo usando e ho fatto le query anche senza dataset, quindi le aggiungo al file)

-- ANALISI CLIENTI
-- Calcolare la spesa totale per ogni cliente sommando i prezzi dei prodotti acquistati
SELECT c.id AS id_cliente, c.email, SUM(p.prezzo)
FROM cliente c
JOIN ordini o ON c.id = o.id_cliente
JOIN prodotto p ON o.id_prodotto = p.id
GROUP BY 1, 2;

-- Ordinare i clienti in base alla spesa totale e identificare i top spender
SELECT c.id AS id_cliente, c.email, SUM(p.prezzo)
FROM cliente c
JOIN ordini o ON c.id = o.id_cliente
JOIN prodotto p ON o.id_prodotto = p.id
GROUP BY 1, 2
ORDER BY 3 DESC;

-- ANALISI PRODOTTI

-- Determinare il fatturato totale generato da ciascun prodotto
select p.nome, p.prezzo, count(*) numero_ordini, sum(p.prezzo) as fatturato from prodotto as p
join ordini on p.id = ordini.id_prodotto
group by p.nome, p.prezzo;

-- Ordinare i prodotti in base al fatturato totale per identificare i best-seller
select p.nome, p.prezzo, count(*) numero_ordini, sum(p.prezzo) as fatturato from prodotto as p
join ordini on p.id = ordini.id_prodotto
group by p.nome, p.prezzo
order by fatturato desc;

-- ANALISI TEMPORALE

-- Aggregare i dati delle vendite per giorno della settimana
select count(*) numero_ordini, date_format((o.data), '%W') as giorno_settimana
from ordini as o 
group by weekday(o.data), giorno_settimana
order by weekday(o.data);

-- Calcolare il fatturato medio giornaliero e individuare i giorni con la media più alta
#il date format lo uso per estrarre il giorno della settimana come stringa
#il weekday lo uso per prendere il numero per raggruppare in base al giorno

#senza dataset
select date_format((o.data), '%W') as giorno_settimana, avg(p.prezzo) as fatturato_medio
from ordini as o JOIN prodotto as p ON o.id_prodotto = p.id
group by weekday(o.data), giorno_settimana
order by fatturato_medio desc;

-- ANALISI ORDINI
-- Calcolare il numero di prodotti per ciascun ordine

select o.id_cliente, o.data, count(*) numero_prodotti
from ordini as o
group by o.id_cliente, o.data;

-- Determinare la media e la distribuzione del numero di prodotti per ordine
select numero_prodotti, count(*) numero_ordini
from
	(select o.id_cliente, o.data, count(*) numero_prodotti
	from ordini as o
	group by o.id_cliente, o.data) as prodotti_ordine
group by numero_prodotti;

select avg(numero_prodotti)
from
	(select o.id_cliente, o.data, count(*) numero_prodotti
	from ordini as o
	group by o.id_cliente, o.data) as prodotti_ordine;