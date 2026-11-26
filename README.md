<h1 align="center">🛒 Online Shop: Oracle SQL &amp; PL/SQL Database</h1>

<p align="center">
  <b>Database Management Systems (SGBD) project</b><br>
  Hăbeanu Flavius-Ștefan · Series 24, Group 244 · Academic year 2025–2026
</p>

<p align="center">
  <a href="docs/Proiect-SGBD-Habeanu-Flavius-Stefan-RO.docx">
    <img src="https://img.shields.io/badge/OPEN%20THE%20FULL%20PROJECT%20DOCUMENT-Romanian%20version%20(.docx)-2B579A?style=for-the-badge&logo=microsoftword&logoColor=white" alt="Open the full project document (Romanian, .docx)" height="60">
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Oracle%20Database-19c-F80000?logo=oracle&logoColor=white" alt="Oracle 19c">
  <img src="https://img.shields.io/badge/Language-SQL%20%7C%20PL%2FSQL-336791" alt="SQL | PL/SQL">
  <img src="https://img.shields.io/badge/IDE-Oracle%20SQL%20Developer-6DB33F" alt="SQL Developer">
  <img src="https://img.shields.io/badge/OS-Windows%2011-0078D6?logo=windows&logoColor=white" alt="Windows 11">
</p>

---

## Entity-Relationship Diagram (ERD)

<p align="center">
  <img src="docs/diagrams/erd.png" alt="Entity-Relationship Diagram" width="100%">
</p>

## Conceptual Diagram

<p align="center">
  <img src="docs/diagrams/conceptual_diagram.png" alt="Conceptual Diagram" width="100%">
</p>

> Entity, relationship and attribute names are in Romanian, as the course required. The [glossary](#glossary-romanian--english) translates every one of them.

---

## Table of Contents

- [Introduction](#introduction)
- [1. What the database is for](#1-what-the-database-is-for)
- [2–3. ERD and conceptual diagram](#2-3-erd-and-conceptual-diagram)
- [Business rules](#business-rules)
- [Tables and attributes](#tables-and-attributes)
- [Glossary (Romanian → English)](#glossary-romanian--english)
- [Repository structure](#repository-structure)
- [How to run](#how-to-run)
- [4. Creating the tables and constraints](#4-creating-the-tables-and-constraints)
- [5. Populating the tables](#5-populating-the-tables)
- [6. Stored procedure with all 3 collection types](#6-stored-procedure-with-all-3-collection-types)
- [7. Stored procedure with two dependent cursors](#7-stored-procedure-with-two-dependent-cursors)
- [8. Stored function with exception handling](#8-stored-function-with-exception-handling)
- [9. Stored procedure with user-defined exceptions](#9-stored-procedure-with-user-defined-exceptions)
- [10. Statement-level DML trigger](#10-statement-level-dml-trigger)
- [11. Row-level DML trigger](#11-row-level-dml-trigger)
- [12. DDL trigger](#12-ddl-trigger)
- [13. Package for an integrated workflow](#13-package-for-an-integrated-workflow)

---

## Introduction

For this project I built the database of an **online shop that sells a wide range of products**. I picked e-commerce because it is a current, practical field, and building the database helped me understand what happens behind a real sales website. The goal was a database that can process data when needed: from organising products into categories and managing stock, to administering customer accounts and processing the final orders.

**Technical setup**

| Component | Used |
|---|---|
| DBMS | Oracle Database **19c** |
| Client / IDE | Oracle **SQL Developer** |
| Operating system | Windows 11 (personal computer) |
| Virtualisation | None: the database server was installed directly on the host OS |

I chose not to use a virtual machine. Installing the server directly on the operating system made the environment easier to configure and gave better execution speed, without the extra resources virtualisation would have used. This let me test and run the SQL scripts quickly.

---

## 1. What the database is for

The main purpose of the database is to **organise a large amount of information and link it logically**, something that would be impossible to do by hand or with plain files. Without this structure it would be very hard to know in real time which products are still in stock, which categories sell best, or to keep an accurate record of income.

- **Product catalogue.** It stores the price, manufacturer and available stock of every product, and the stock is updated automatically after each sale.
- **Customers.** Contact details and addresses are saved, so customers do not have to type them again for every new order.
- **Orders.** This is the most important part. The database records exactly which products were bought, **at what price at the moment of purchase**, and how they were delivered and paid for. That gives a complete, clear picture of the whole business.

I also wanted the design to be practical for a real shop:

- A separate **product image** table, because a product needs several pictures (front, side, details) to convince a customer.
- **Manufacturers** and **categories** live in their own tables, which makes filtering on the website easy (for example, showing only one category).
- **Shipping methods** and **payment methods** have dedicated tables, so there are no mistakes at checkout when the customer's choice is recorded.

## 2-3. ERD and conceptual diagram

Both diagrams are shown [at the top of this page](#entity-relationship-diagram-erd). The ERD shows the entities, their primary keys and the cardinalities of the relationships. The conceptual diagram adds every attribute, the foreign keys, and the associative table `PRODUS_COMANDA` that resolves the many-to-many relationship between orders and products.

## Business rules

**Orders, payment and shipping**
- An order has **exactly one** payment method. A payment method may be used by zero or many orders.
- An order has **exactly one** shipping method. A shipping method may be used by zero or many orders.

**Customers**
- An order is placed by **exactly one** customer. A customer may place zero or many orders.
- A customer may have zero or many contact entries (e-mail, phone). Each contact belongs to exactly one customer.
- A customer may have zero or many saved addresses, but **only one of them can be the main address** (`este_principala = 1`, otherwise `0`). Each address belongs to exactly one customer.

**Products**
- An order contains **at least one** product. A product may appear in zero or many orders.
- A product is made by **exactly one** manufacturer and belongs to **exactly one** category. It may have zero or many images.
- A manufacturer may make zero or many products, and a category may contain zero or many products. An image belongs to exactly one product.

**Order life-cycle (enforced by triggers)**
- An order with status **`livrata`** (delivered) or **`anulata`** (cancelled) can no longer be modified, which keeps the order history intact.
- An order with status **`procesata`** (processed) can only have its **status** changed.
- Only orders with status **`plasata`** (placed) can be deleted.

**Delivery addresses**
- A delivery address may be used by zero or many orders, and an order has **exactly one** delivery address. This table is useful when a customer wants to ship an order to an address they do not want to save (for example, to a friend).
- A delivery address used by an order with status `livrata`, `procesata` or `anulata` **can no longer be modified or deleted**.

## Tables and attributes

| Table | Attributes and constraints |
|---|---|
| **PRODUCATOR** (manufacturer) | `id_producator` PK `NUMBER(10)` · `nume` `VARCHAR2(100)` NOT NULL, UNIQUE · `tara` `VARCHAR2(50)` NOT NULL · `email` `VARCHAR2(100)` NOT NULL, UNIQUE |
| **CATEGORIE** (category) | `id_categorie` PK `NUMBER(10)` · `nume` `VARCHAR2(100)` NOT NULL, UNIQUE · `descriere` `VARCHAR2(500)` |
| **PRODUS** (product) | `id_produs` PK `NUMBER(10)` · `id_producator` FK NOT NULL · `id_categorie` FK NOT NULL · `nume` `VARCHAR2(255)` NOT NULL · `pret` `NUMBER(10,2)` NOT NULL, ≥ 0 · `stoc` `NUMBER(10)` DEFAULT 0, ≥ 0 |
| **IMAGINE_PRODUS** (product image) | `id_imagine` PK `NUMBER(10)` · `id_produs` FK NOT NULL · `dimensiune` `NUMBER(10,2)` NOT NULL, ≥ 0 (size in MB) · `data_adaugare` `DATE` DEFAULT `SYSDATE` · `cale_fisier` `VARCHAR2(500)` NOT NULL, UNIQUE |
| **CLIENT** (customer) | `id_client` PK `NUMBER(10)` · `nume` `VARCHAR2(100)` NOT NULL · `prenume` `VARCHAR2(100)` NOT NULL · `parola` `VARCHAR2(255)` NOT NULL · `data_inregistrare` `DATE` DEFAULT `SYSDATE` |
| **CONTACT** | `id_contact` PK `NUMBER(10)` · `id_client` FK NOT NULL · `tip` `VARCHAR2(50)` NOT NULL (e.g. *Email*, *Telefon*) · `valoare` `VARCHAR2(255)` NOT NULL · `status` `VARCHAR2(20)` NOT NULL, one of `activ` / `inactiv` |
| **ADRESA** (saved address) | `id_adresa` PK `NUMBER(10)` · `id_client` FK NOT NULL · `este_principala` `NUMBER(1)` NOT NULL DEFAULT 0, one of 0 / 1 · `strada` `VARCHAR2(255)` NOT NULL · `oras` `VARCHAR2(100)` NOT NULL · `judet` `VARCHAR2(100)` NOT NULL |
| **TRANSPORT** (shipping) | `id_transport` PK `NUMBER(10)` · `firma` `VARCHAR2(100)` NOT NULL · `timp` `NUMBER(10,2)` NOT NULL, ≥ 0 (hours) · `cost` `NUMBER(10,2)` NOT NULL, ≥ 0 |
| **MOD_PLATA** (payment method) | `id_plata` PK `NUMBER(10)` · `nume_metoda` `VARCHAR2(100)` NOT NULL, UNIQUE (e.g. *cash*, *card*) · `descriere` `VARCHAR2(500)` |
| **ADRESA_LIVRARE** (delivery address) | `id_adresa_liv` PK `NUMBER(10)` · `strada` `VARCHAR2(200)` NOT NULL · `oras` `VARCHAR2(100)` NOT NULL · `judet` `VARCHAR2(100)` NOT NULL |
| **COMANDA** (order) | `id_comanda` PK `NUMBER(10)` · `id_client`, `id_transport`, `id_plata`, `id_adresa_liv` FK NOT NULL · `data` `DATE` DEFAULT `SYSDATE` · `status` `VARCHAR2(50)` NOT NULL, one of `plasata` / `procesata` / `livrata` / `anulata` |
| **PRODUS_COMANDA** (order line, associative) | PK (`id_comanda`, `id_produs`), both FK · `cantitate` `NUMBER(10)` NOT NULL, > 0 · `pret_vanzare` `NUMBER(10,2)` NOT NULL, ≥ 0 (price at the moment of sale) |

Besides the column constraints, the schema also has:
- `idx_client_adresa_principala`, a **function-based unique index** that allows at most one main address per customer;
- the triggers `MODIFICARE_LIVRARE` and `BLOCARE_MODIFICARE_COMANDA`, which enforce the order life-cycle rules above.

## Glossary (Romanian → English)

<details>
<summary><b>Show glossary</b></summary>

| Romanian | English | | Romanian | English |
|---|---|---|---|---|
| producator | manufacturer | | comanda | order |
| categorie | category | | produs_comanda | order line |
| produs | product | | cantitate | quantity |
| imagine_produs | product image | | pret / pret_vanzare | price / sale price |
| client | customer | | stoc | stock |
| adresa / adresa_livrare | address / delivery address | | dimensiune | size |
| mod_plata | payment method | | cale_fisier | file path |
| transport / firma | shipping / company | | data_inregistrare | registration date |
| nume / prenume | last name / first name | | este_principala | is main (address) |
| tara / oras / judet / strada | country / city / county / street | | parola | password |
| plasata | placed | | procesata | processed |
| livrata | delivered | | anulata | cancelled |
| activ / inactiv | active / inactive | | descriere | description |
| Ramburs | cash on delivery | | Machiaj / Incaltaminte | make-up / footwear |
| venit | revenue | | puncte / rang | points / rank |
| istoric_modificari | change log | | permisa / respinsa | allowed / rejected |

</details>

---

## Repository structure

```
.
├── README.md
├── docs/
│   ├── Proiect-SGBD-Habeanu-Flavius-Stefan-RO.docx   # full project document (Romanian)
│   └── diagrams/
│       ├── erd.png
│       └── conceptual_diagram.png
└── exercises/
    ├── run_all.sql                       # runs exercises 4 → 13 in order
    ├── 00_cleanup/                       # helper: drops every project object
    ├── 04_create_tables/                 # tables, constraints, index, integrity triggers
    ├── 05_insert_data/                   # sample data
    ├── 06_collections/                   # VARRAY + nested table + associative array
    ├── 07_cursors/                       # explicit cursor + dependent parameterized cursor
    ├── 08_function_exceptions/           # function, 3 tables, predefined + custom exceptions
    ├── 09_procedure_exceptions/          # procedure, 5 tables, custom exceptions
    ├── 10_dml_statement_trigger/         # statement-level DML trigger
    ├── 11_dml_row_trigger/               # row-level DML trigger
    ├── 12_ddl_trigger/                   # schema-level DDL trigger + audit table
    └── 13_package/                       # package with types, functions, procedures
```

Each exercise folder contains a runnable **`.sql`** script and a **`screenshots/`** folder with the original results from SQL Developer.

## How to run

1. Connect to an Oracle Database (developed on **19c**, any 12c+ version works) with a user that can create tables, triggers, procedures and packages.
2. *(Optional)* Run `exercises/00_cleanup/00_cleanup.sql` to start from an empty schema.
3. Either run the scripts one by one in numeric order, or run them all at once from inside the `exercises/` folder:

   ```sql
   @run_all.sql
   ```

   In SQL Developer, open a script and press **F5** (*Run Script*). Turn on the **DBMS Output** panel to see the procedure results.

> [!NOTE]
> Exercises 6–13 depend on the tables and data from exercises 4 and 5. After exercise 12, its DDL trigger blocks `DROP` on the main tables. `00_cleanup.sql` removes that trigger first.

---

## 4. Creating the tables and constraints

> **Requirement:** Implement the conceptual diagram in Oracle. Define all the tables and add every integrity constraint needed (primary keys, foreign keys, etc.).

The script creates the 12 tables with their PK / FK / NOT NULL / UNIQUE / CHECK constraints, the function-based unique index for the main address, and two triggers that enforce the business rules:

- **`MODIFICARE_LIVRARE`** blocks `UPDATE` / `DELETE` on a delivery address that is linked to an order whose status is not `plasata` (error `ORA-20015`).
- **`BLOCARE_MODIFICARE_COMANDA`** allows deleting an order only while it is `plasata` (`ORA-20017`), forbids any change to `livrata` / `anulata` orders (`ORA-20016`), and allows only status changes on `procesata` orders (`ORA-20018`).

📄 Script: [`exercises/04_create_tables/04_create_tables.sql`](exercises/04_create_tables/04_create_tables.sql)

<details>
<summary><b>Show SQL code</b></summary>

```sql
CREATE TABLE PRODUCATOR (
    id_producator NUMBER(10) PRIMARY KEY,
    nume VARCHAR2(100) NOT NULL UNIQUE,
    tara VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) NOT NULL UNIQUE
);

CREATE TABLE CATEGORIE (
    id_categorie NUMBER(10) PRIMARY KEY,
    nume VARCHAR2(100) NOT NULL UNIQUE,
    descriere VARCHAR2(500)
);

CREATE TABLE PRODUS (
    id_produs NUMBER(10) PRIMARY KEY,
    id_producator NUMBER(10) NOT NULL,
    id_categorie NUMBER(10) NOT NULL,
    nume VARCHAR2(255) NOT NULL,
    pret NUMBER(10, 2) NOT NULL,
    stoc NUMBER(10) DEFAULT 0,
    CONSTRAINT fk_produs_producator FOREIGN KEY (id_producator) REFERENCES PRODUCATOR(id_producator),
    CONSTRAINT fk_produs_categorie FOREIGN KEY (id_categorie) REFERENCES CATEGORIE(id_categorie),
    CONSTRAINT check_pret_pozitiv CHECK (pret >= 0),
    CONSTRAINT check_stoc_pozitiv CHECK (stoc >= 0)
);

CREATE TABLE IMAGINE_PRODUS (
    id_imagine NUMBER(10) PRIMARY KEY,
    id_produs NUMBER(10) NOT NULL,
    dimensiune NUMBER(10, 2) NOT NULL,
    data_adaugare DATE DEFAULT SYSDATE,
    cale_fisier VARCHAR2(500) NOT NULL UNIQUE,
    CONSTRAINT fk_imagine_produs_ref FOREIGN KEY (id_produs) REFERENCES PRODUS(id_produs),
    CONSTRAINT check_dim_pozitiv CHECK (dimensiune >= 0)
);

CREATE TABLE CLIENT (
    id_client NUMBER(10) PRIMARY KEY,
    nume VARCHAR2(100) NOT NULL,
    prenume VARCHAR2(100) NOT NULL,
    parola VARCHAR2(255) NOT NULL,
    data_inregistrare DATE DEFAULT SYSDATE
);

CREATE TABLE CONTACT (
    id_contact NUMBER(10) PRIMARY KEY,
    id_client NUMBER(10) NOT NULL,
    tip VARCHAR2(50) NOT NULL,
    valoare VARCHAR2(255) NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT fk_contact_client_ref FOREIGN KEY (id_client) REFERENCES CLIENT(id_client),
    CONSTRAINT check_status_contact CHECK (status IN ('activ', 'inactiv'))
);


CREATE TABLE ADRESA (
    id_adresa NUMBER(10) PRIMARY KEY,
    id_client NUMBER(10) NOT NULL,
    este_principala NUMBER(1) DEFAULT 0 NOT NULL,
    strada VARCHAR2(255) NOT NULL,
    oras VARCHAR2(100) NOT NULL,
    judet VARCHAR2(100) NOT NULL,
    CONSTRAINT check_este_principala CHECK (este_principala IN (0, 1)),
    CONSTRAINT fk_adresa_client_ref FOREIGN KEY (id_client) REFERENCES CLIENT(id_client)
);

CREATE UNIQUE INDEX idx_client_adresa_principala ON ADRESA (CASE WHEN este_principala = 1 THEN id_client ELSE NULL END);

CREATE TABLE TRANSPORT (
    id_transport NUMBER(10) PRIMARY KEY,
    firma VARCHAR2(100) NOT NULL,
    timp NUMBER(10, 2) NOT NULL,
    cost NUMBER(10, 2) NOT NULL,
    CONSTRAINT check_cost_transport CHECK (cost >= 0),
    CONSTRAINT check_timp_pozitiv CHECK (timp >= 0)
);

CREATE TABLE MOD_PLATA (
    id_plata NUMBER(10) PRIMARY KEY,
    nume_metoda VARCHAR2(100) NOT NULL UNIQUE,
    descriere VARCHAR2(500)
);

CREATE TABLE ADRESA_LIVRARE (
    id_adresa_liv NUMBER(10) PRIMARY KEY,
    strada VARCHAR2(200) NOT NULL,
    oras VARCHAR2(100) NOT NULL,
    judet VARCHAR2(100) NOT NULL
);

CREATE TABLE COMANDA (
    id_comanda NUMBER(10) PRIMARY KEY,
    id_client NUMBER(10) NOT NULL,
    id_transport NUMBER(10) NOT NULL,
    id_plata NUMBER(10) NOT NULL,
    id_adresa_liv NUMBER(10) NOT NULL,
    data DATE DEFAULT SYSDATE,
    status VARCHAR2(50) NOT NULL,
    CONSTRAINT fk_comanda_client FOREIGN KEY (id_client) REFERENCES CLIENT(id_client),
    CONSTRAINT fk_comanda_transport FOREIGN KEY (id_transport) REFERENCES TRANSPORT(id_transport),
    CONSTRAINT fk_comanda_plata FOREIGN KEY (id_plata) REFERENCES MOD_PLATA(id_plata),
    CONSTRAINT fk_comanda_livrare FOREIGN KEY (id_adresa_liv) REFERENCES ADRESA_LIVRARE(id_adresa_liv),
    CONSTRAINT check_status_comanda CHECK (status IN ('plasata', 'procesata', 'livrata', 'anulata'))
);

CREATE TABLE PRODUS_COMANDA (
    id_comanda NUMBER(10),
    id_produs NUMBER(10),
    cantitate NUMBER(10) NOT NULL,
    pret_vanzare NUMBER(10, 2) NOT NULL,
    PRIMARY KEY (id_comanda, id_produs),
    CONSTRAINT fk_pc_comanda_ref FOREIGN KEY (id_comanda) REFERENCES COMANDA(id_comanda),
    CONSTRAINT fk_pc_produs_ref FOREIGN KEY (id_produs) REFERENCES PRODUS(id_produs),
    CONSTRAINT check_cantitate_pozitiva CHECK (cantitate > 0),
    CONSTRAINT check_pret_vanzare_pozitiv CHECK (pret_vanzare >= 0)
);

CREATE OR REPLACE TRIGGER MODIFICARE_LIVRARE
BEFORE UPDATE OR DELETE ON ADRESA_LIVRARE
FOR EACH ROW
DECLARE
   v_count NUMBER;
BEGIN
   SELECT COUNT(*)
   INTO v_count
   FROM COMANDA
   WHERE id_adresa_liv = :OLD.id_adresa_liv
     AND status <> 'plasata';
   IF v_count > 0 THEN
       RAISE_APPLICATION_ERROR(
           -20015,
           'Adresa de livrare nu poate fi modificata sau stearsa deoarece este legata de comenzi in curs de procesare sau finalizate.'
       );
   END IF;
END;
/

CREATE OR REPLACE TRIGGER BLOCARE_MODIFICARE_COMANDA
BEFORE UPDATE OR DELETE ON COMANDA
FOR EACH ROW
BEGIN
   IF DELETING THEN
       IF :OLD.status <> 'plasata' THEN
           RAISE_APPLICATION_ERROR(
               -20017,
               'Nu se pot sterge comenzi decat daca sunt in stadiul "plasata".'
           );
       END IF;
   END IF;

   IF UPDATING THEN
       IF :OLD.status IN ('anulata', 'livrata') THEN
           RAISE_APPLICATION_ERROR(
               -20016,
               'Comanda este in stare anulata/livrata si nu mai permite modificari.'
           );
       END IF;

       IF :OLD.status = 'procesata' THEN
           IF :NEW.id_client <> :OLD.id_client
           OR :NEW.id_transport <> :OLD.id_transport
           OR :NEW.id_plata <> :OLD.id_plata
           OR :NEW.id_adresa_liv <> :OLD.id_adresa_liv
           OR TRUNC(:NEW.data) <> TRUNC(:OLD.data) THEN
               RAISE_APPLICATION_ERROR(
                   -20018,
                   'In stadiul procesata se poate schimba doar statusul.'
               );
           END IF;
       END IF;
   END IF;
END;
/
```

</details>

<details>
<summary><b>Show screenshots (15)</b></summary>

**CREATE TABLE PRODUCATOR**

<img src="exercises/04_create_tables/screenshots/01_table_producator.png" alt="CREATE TABLE PRODUCATOR">

**CREATE TABLE CATEGORIE**

<img src="exercises/04_create_tables/screenshots/02_table_categorie.png" alt="CREATE TABLE CATEGORIE">

**CREATE TABLE PRODUS**

<img src="exercises/04_create_tables/screenshots/03_table_produs.png" alt="CREATE TABLE PRODUS">

**CREATE TABLE IMAGINE_PRODUS**

<img src="exercises/04_create_tables/screenshots/04_table_imagine_produs.png" alt="CREATE TABLE IMAGINE_PRODUS">

**CREATE TABLE CLIENT**

<img src="exercises/04_create_tables/screenshots/05_table_client.png" alt="CREATE TABLE CLIENT">

**CREATE TABLE CONTACT**

<img src="exercises/04_create_tables/screenshots/06_table_contact.png" alt="CREATE TABLE CONTACT">

**CREATE TABLE ADRESA**

<img src="exercises/04_create_tables/screenshots/07_table_adresa.png" alt="CREATE TABLE ADRESA">

**Unique index on ADRESA + CREATE TABLE TRANSPORT**

<img src="exercises/04_create_tables/screenshots/08_index_and_table_transport.png" alt="Unique index on ADRESA + CREATE TABLE TRANSPORT">

**CREATE TABLE MOD_PLATA**

<img src="exercises/04_create_tables/screenshots/09_table_mod_plata.png" alt="CREATE TABLE MOD_PLATA">

**CREATE TABLE ADRESA_LIVRARE**

<img src="exercises/04_create_tables/screenshots/10_table_adresa_livrare.png" alt="CREATE TABLE ADRESA_LIVRARE">

**CREATE TABLE COMANDA**

<img src="exercises/04_create_tables/screenshots/11_table_comanda.png" alt="CREATE TABLE COMANDA">

**CREATE TABLE PRODUS_COMANDA**

<img src="exercises/04_create_tables/screenshots/12_table_produs_comanda.png" alt="CREATE TABLE PRODUS_COMANDA">

**Trigger MODIFICARE_LIVRARE**

<img src="exercises/04_create_tables/screenshots/13_trigger_modificare_livrare.png" alt="Trigger MODIFICARE_LIVRARE">

**Trigger BLOCARE_MODIFICARE_COMANDA (part 1)**

<img src="exercises/04_create_tables/screenshots/14_trigger_blocare_modificare_comanda_1.png" alt="Trigger BLOCARE_MODIFICARE_COMANDA (part 1)">

**Trigger BLOCARE_MODIFICARE_COMANDA (part 2)**

<img src="exercises/04_create_tables/screenshots/15_trigger_blocare_modificare_comanda_2.png" alt="Trigger BLOCARE_MODIFICARE_COMANDA (part 2)">


</details>

## 5. Populating the tables

> **Requirement:** Add coherent data to the tables: at least 5 rows for every independent entity and at least 10 rows for every associative table.

| Table | Rows | | Table | Rows |
|---|---:|---|---|---:|
| PRODUCATOR | 10 | | CONTACT | 10 |
| CATEGORIE | 10 | | ADRESA | 10 |
| TRANSPORT | 5 | | ADRESA_LIVRARE | 13 |
| MOD_PLATA | 5 | | COMANDA | 10 |
| CLIENT | 5 | | PRODUS_COMANDA | 15 |
| PRODUS | 15 | | IMAGINE_PRODUS | 10 |

The data describes a realistic shop: manufacturers such as Apple, Samsung, Sony, Nike, L'Oréal and Zara; categories from phones and TVs to make-up and footwear; Romanian couriers (Fan Courier, Sameday, DPD, DHL, GLS); and orders in every status (`plasata`, `procesata`, `livrata`, `anulata`).

📄 Script: [`exercises/05_insert_data/05_insert_data.sql`](exercises/05_insert_data/05_insert_data.sql)

<details>
<summary><b>Show SQL code</b></summary>

```sql
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (1, 'Apple Inc.', 'SUA', 'contact@apple.com');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (2, 'Samsung Electronics', 'Coreea de Sud', 'support@samsung.com');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (3, 'Sony Corporation', 'Japonia', 'info@sony.jp');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (4, 'Bosch GmbH', 'Germania', 'service@bosch.de');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (5, 'LG Electronics', 'Coreea de Sud', 'contact@lg.com');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (6, 'Nike Inc.', 'SUA', 'official@nike.com');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (7, 'L Oreal', 'Franta', 'beauty@loreal.fr');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (8, 'Zara ITX', 'Spania', 'customer@zara.es');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (9, 'Sephora', 'Franta', 'hello@sephora.com');
INSERT INTO PRODUCATOR (id_producator, nume, tara, email) VALUES (10, 'Adidas Group', 'Germania', 'contact@adidas.de');

INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (1, 'Telefoane', 'Smartphone-uri si accesorii');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (2, 'Laptopuri', 'Laptopuri de gaming si office');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (3, 'Televizoare', 'Smart TV-uri 4K si OLED');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (4, 'Electrocasnice', 'Masini de spalat si frigidere');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (5, 'Audio', 'Casti si sisteme audio');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (6, 'Machiaj', 'Produse cosmetice pentru machiaj');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (7, 'Incaltaminte', 'Pantofi sport si casual');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (8, 'Imbracaminte', 'Haine dama si barbati');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (9, 'Parfumuri', 'Esente si ape de toaleta');
INSERT INTO CATEGORIE (id_categorie, nume, descriere) VALUES (10, 'Accesorii Sport', 'Echipamente pentru antrenament');

INSERT INTO TRANSPORT (id_transport, firma, timp, cost) VALUES (1, 'Fan Courier', 24.0, 19.99);
INSERT INTO TRANSPORT (id_transport, firma, timp, cost) VALUES (2, 'Sameday', 48.0, 15.00);
INSERT INTO TRANSPORT (id_transport, firma, timp, cost) VALUES (3, 'DPD', 72.0, 12.50);
INSERT INTO TRANSPORT (id_transport, firma, timp, cost) VALUES (4, 'DHL Express', 12.0, 45.00);
INSERT INTO TRANSPORT (id_transport, firma, timp, cost) VALUES (5, 'GLS', 36.0, 18.00);

INSERT INTO MOD_PLATA (id_plata, nume_metoda, descriere) VALUES (1, 'Card Online', 'Plata securizata prin procesator');
INSERT INTO MOD_PLATA (id_plata, nume_metoda, descriere) VALUES (2, 'Ramburs', 'Plata la livrare');
INSERT INTO MOD_PLATA (id_plata, nume_metoda, descriere) VALUES (3, 'Transfer Bancar', 'Ordin de plata prin banca');
INSERT INTO MOD_PLATA (id_plata, nume_metoda, descriere) VALUES (4, 'Apple Pay', 'Plata rapida iOS');
INSERT INTO MOD_PLATA (id_plata, nume_metoda, descriere) VALUES (5, 'Google Pay', 'Plata rapida Android');

INSERT INTO CLIENT (id_client, nume, prenume, parola, data_inregistrare) VALUES (1, 'Habeanu', 'Ion', 'hash_parola_1', TO_DATE('2025-01-10', 'YYYY-MM-DD'));
INSERT INTO CLIENT (id_client, nume, prenume, parola, data_inregistrare) VALUES (2, 'Ionanascu', 'Maria', 'hash_parola_2', TO_DATE('2025-02-15', 'YYYY-MM-DD'));
INSERT INTO CLIENT (id_client, nume, prenume, parola, data_inregistrare) VALUES (3, 'Dumitrascu', 'Ana', 'hash_parola_3', TO_DATE('2025-03-01', 'YYYY-MM-DD'));
INSERT INTO CLIENT (id_client, nume, prenume, parola, data_inregistrare) VALUES (4, 'Stanescu', 'George', 'hash_parola_4', TO_DATE('2025-04-20', 'YYYY-MM-DD'));
INSERT INTO CLIENT (id_client, nume, prenume, parola, data_inregistrare) VALUES (5, 'Radu', 'Elena', 'hash_parola_5', TO_DATE('2025-05-05', 'YYYY-MM-DD'));

INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (1, 1, 1, 'iPhone 15 Pro', 5499.00, 50);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (2, 2, 1, 'Galaxy S24 Ultra', 5200.00, 30);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (3, 3, 3, 'Sony Bravia XR', 7500.00, 10);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (4, 4, 4, 'Frigider Bosch NoFrost', 3200.00, 15);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (5, 5, 3, 'LG OLED C3', 6800.00, 20);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (6, 6, 7, 'Nike Air Force 1', 549.99, 100);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (7, 7, 6, 'Mascara Lash Paradise', 65.00, 200);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (8, 8, 8, 'Rochie Satin Zara', 199.90, 45);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (9, 9, 9, 'Parfum Chanel N5', 650.00, 15);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (10, 10, 10, 'Geanta Sport Adidas', 120.00, 60);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (11, 7, 6, 'Ruj Matte Signature', 45.00, 150);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (12, 6, 8, 'Hanorac Nike Sportswear', 280.00, 80);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (13, 9, 6, 'Fond de Ten Sephora', 95.00, 120);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (14, 8, 8, 'Blugi Zara Slim Fit', 159.00, 70);
INSERT INTO PRODUS (id_produs, id_producator, id_categorie, nume, pret, stoc) VALUES (15, 10, 7, 'Adidas Stan Smith', 420.00, 55);

INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (1, 1, 2.5, SYSDATE, '/img/ip15p_front.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (2, 6, 1.8, SYSDATE, '/img/nike_af1.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (3, 7, 0.5, SYSDATE, '/img/loreal_mascara.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (4, 8, 1.2, SYSDATE, '/img/zara_rochie.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (5, 9, 0.9, SYSDATE, '/img/chanel5.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (6, 11, 0.4, SYSDATE, '/img/ruj_matte.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (7, 12, 1.1, SYSDATE, '/img/nike_hanorac.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (8, 13, 0.7, SYSDATE, '/img/sephora_foundation.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (9, 14, 1.0, SYSDATE, '/img/zara_jeans.jpg');
INSERT INTO IMAGINE_PRODUS (id_imagine, id_produs, dimensiune, data_adaugare, cale_fisier) VALUES (10, 15, 1.5, SYSDATE, '/img/stan_smith.jpg');

INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (1, 1, 'Email', 'ion.habeanu@gmail.com', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (2, 1, 'Telefon', '0722111222', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (3, 2, 'Email', 'maria.ionanascu@yahoo.com', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (4, 3, 'Email', 'ana.dumitrascu@outlook.com', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (5, 3, 'Telefon', '0733444555', 'inactiv');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (6, 4, 'Email', 'george.stanescu@gmail.com', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (7, 4, 'Telefon', '0744555666', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (8, 5, 'Email', 'elena.radu@gmail.com', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (9, 2, 'Telefon', '0755666777', 'activ');
INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) VALUES (10, 5, 'Telefon', '0766777888', 'inactiv');

INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (1, 1, 1, 'Strada Victoriei 10', 'Bucuresti', 'Sector 1');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (2, 1, 0, 'Soseaua Pipera 44', 'Bucuresti', 'Ilfov');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (3, 2, 1, 'Strada Unirii 5', 'Cluj-Napoca', 'Cluj');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (4, 3, 1, 'Bulevardul Revolutiei 21', 'Timisoara', 'Timis');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (5, 4, 1, 'Strada Mare 1', 'Iasi', 'Iasi');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (6, 5, 1, 'Strada Toamnei 12', 'Brasov', 'Brasov');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (7, 5, 0, 'Strada Primaverii 2', 'Sacele', 'Brasov');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (8, 2, 0, 'Calea Floresti 100', 'Cluj-Napoca', 'Cluj');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (9, 3, 0, 'Strada Daliei 4', 'Timisoara', 'Timis');
INSERT INTO ADRESA (id_adresa, id_client, este_principala, strada, oras, judet) VALUES (10, 4, 0, 'Strada Pacurari 15', 'Iasi', 'Iasi');

INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (1, 'Strada Victoriei 10', 'Bucuresti', 'Sector 1');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (2, 'Strada Unirii 5', 'Cluj-Napoca', 'Cluj');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (3, 'Bulevardul Revolutiei 21', 'Timisoara', 'Timis');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (4, 'Strada Mare 1', 'Iasi', 'Iasi');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (5, 'Strada Toamnei 12', 'Brasov', 'Brasov');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (6, 'Strada Victoriei 10', 'Bucuresti', 'Sector 1');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (7, 'Calea Floresti 100', 'Cluj-Napoca', 'Cluj');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (8, 'Strada Daliei 4', 'Timisoara', 'Timis');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (9, 'Strada Pacurari 15', 'Iasi', 'Iasi');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (10, 'Strada Primaverii 2', 'Sacele', 'Brasov');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (11, 'Soseaua Pipera 42', 'Bucuresti', 'Ilfov');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (12, 'Strada Republicii 15', 'Oradea', 'Bihor');
INSERT INTO ADRESA_LIVRARE (id_adresa_liv, strada, oras, judet) VALUES (13, 'Bulevardul Tomis 200', 'Constanta', 'Constanta');

INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (1, 1, 1, 1, 1, SYSDATE, 'plasata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (2, 2, 2, 2, 2, SYSDATE, 'procesata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (3, 3, 1, 1, 3, SYSDATE, 'livrata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (4, 4, 3, 3, 4, SYSDATE, 'plasata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (5, 5, 4, 4, 5, SYSDATE, 'procesata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (6, 1, 5, 5, 6, SYSDATE, 'livrata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (7, 2, 1, 1, 7, SYSDATE, 'anulata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (8, 3, 2, 2, 8, SYSDATE, 'plasata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (9, 4, 1, 1, 9, SYSDATE, 'livrata');
INSERT INTO COMANDA (id_comanda, id_client, id_transport, id_plata, id_adresa_liv, data, status) VALUES (10, 5, 2, 2, 10, SYSDATE, 'procesata');

INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (1, 6, 1, 549.99);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (1, 11, 2, 45.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (2, 7, 1, 65.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (2, 8, 1, 199.90);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (3, 9, 1, 650.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (4, 12, 1, 280.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (5, 13, 1, 95.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (6, 15, 1, 420.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (7, 14, 2, 159.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (8, 10, 1, 120.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (9, 6, 2, 549.99);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (10, 11, 3, 45.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (3, 15, 1, 420.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (5, 7, 2, 65.00);
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare) VALUES (10, 1, 1, 5499.00);

COMMIT;
```

</details>

<details>
<summary><b>Show screenshots (13)</b></summary>

**INSERT INTO PRODUCATOR**

<img src="exercises/05_insert_data/screenshots/01_producator.png" alt="INSERT INTO PRODUCATOR">

**INSERT INTO CATEGORIE**

<img src="exercises/05_insert_data/screenshots/02_categorie.png" alt="INSERT INTO CATEGORIE">

**INSERT INTO TRANSPORT**

<img src="exercises/05_insert_data/screenshots/03_transport.png" alt="INSERT INTO TRANSPORT">

**INSERT INTO MOD_PLATA**

<img src="exercises/05_insert_data/screenshots/04_mod_plata.png" alt="INSERT INTO MOD_PLATA">

**INSERT INTO CLIENT**

<img src="exercises/05_insert_data/screenshots/05_client.png" alt="INSERT INTO CLIENT">

**INSERT INTO PRODUS**

<img src="exercises/05_insert_data/screenshots/06_produs.png" alt="INSERT INTO PRODUS">

**INSERT INTO IMAGINE_PRODUS**

<img src="exercises/05_insert_data/screenshots/07_imagine_produs.png" alt="INSERT INTO IMAGINE_PRODUS">

**INSERT INTO CONTACT**

<img src="exercises/05_insert_data/screenshots/08_contact.png" alt="INSERT INTO CONTACT">

**INSERT INTO ADRESA**

<img src="exercises/05_insert_data/screenshots/09_adresa.png" alt="INSERT INTO ADRESA">

**INSERT INTO ADRESA_LIVRARE**

<img src="exercises/05_insert_data/screenshots/10_adresa_livrare.png" alt="INSERT INTO ADRESA_LIVRARE">

**INSERT INTO COMANDA**

<img src="exercises/05_insert_data/screenshots/11_comanda.png" alt="INSERT INTO COMANDA">

**INSERT INTO PRODUS_COMANDA**

<img src="exercises/05_insert_data/screenshots/12_produs_comanda.png" alt="INSERT INTO PRODUS_COMANDA">

**COMMIT**

<img src="exercises/05_insert_data/screenshots/13_commit.png" alt="COMMIT">


</details>

---

## 6. Stored procedure with all 3 collection types

> **Requirement:** Describe in natural language a problem solved by an independent stored subprogram that uses all 3 collection types studied. Call the subprogram.

**Problem.** Write a stored subprogram that builds a **financial report for a product category**. The procedure must:

- define an internal list of **priority order statuses** (`plasata` and `procesata`) as a **VARRAY**, used to keep only the sales that are still in progress;
- load every product of the category passed as a parameter into a **nested table** for later processing;
- for each product, compute the total revenue coming **only** from orders with a priority status;
- store the results in an **associative array** (index-by table) that maps each product ID to its revenue;
- print the report at the end.

| Collection | Variable | Role |
|---|---|---|
| `VARRAY(5) OF VARCHAR2(50)` | `v_prioritati` | the priority statuses |
| `TABLE OF NUMBER(10)` (nested table) | `v_produse` | product IDs loaded with `BULK COLLECT` |
| `TABLE OF NUMBER(15,2) INDEX BY PLS_INTEGER` | `v_raport` | revenue per product ID |

📄 Script: [`exercises/06_collections/06_collections.sql`](exercises/06_collections/06_collections.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE EX6_COLECTII (p_id_categorie IN NUMBER) IS
    TYPE t_status_prioritar IS VARRAY(5) OF VARCHAR2(50); -- 1st collection type: VARRAY
    v_prioritati t_status_prioritar := t_status_prioritar('plasata', 'procesata');

    TYPE t_lista_id_produse IS TABLE OF NUMBER(10); -- 2nd collection type: nested table
    v_produse t_lista_id_produse;

    TYPE t_venituri IS TABLE OF NUMBER(15, 2) INDEX BY PLS_INTEGER; -- 3rd collection type: associative array (index-by table)
    v_raport t_venituri;

    v_nume_cat CATEGORIE.nume%TYPE;
    v_venit_total NUMBER(15, 2);
    v_id_curent PLS_INTEGER;
    v_prioritar BOOLEAN;
BEGIN
    SELECT nume INTO v_nume_cat FROM CATEGORIE WHERE id_categorie = p_id_categorie;

    SELECT id_produs BULK COLLECT INTO v_produse FROM PRODUS WHERE id_categorie = p_id_categorie;

    IF v_produse.COUNT > 0 THEN
        FOR i IN v_produse.FIRST .. v_produse.LAST
        LOOP
            v_venit_total := 0;

            FOR r_vanzare IN (
                SELECT pc.cantitate, pc.pret_vanzare, c.status FROM PRODUS_COMANDA pc
                JOIN COMANDA c ON pc.id_comanda = c.id_comanda WHERE pc.id_produs = v_produse(i)
            )
            LOOP
                v_prioritar := FALSE;
                FOR j IN v_prioritati.FIRST .. v_prioritati.LAST LOOP
                    IF r_vanzare.status = v_prioritati(j) THEN
                        v_prioritar := TRUE;
                    END IF;
            END LOOP;
                IF v_prioritar THEN
                    v_venit_total := v_venit_total + (r_vanzare.cantitate * r_vanzare.pret_vanzare);
                END IF;
            END LOOP;

            v_raport(v_produse(i)) := v_venit_total;
        END LOOP;
        DBMS_OUTPUT.PUT_LINE('Afisare pentru categoria: '||UPPER(v_nume_cat));
        
        v_id_curent := v_raport.FIRST;
        WHILE v_id_curent IS NOT NULL LOOP
            DBMS_OUTPUT.PUT_LINE('ID Produs: '||v_id_curent||' | Venit din comenzi prioritare: '||v_raport(v_id_curent)||' RON');
            v_id_curent := v_raport.NEXT(v_id_curent);
        END LOOP;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Categoria nu are produse asociate');
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Categoria cu ID-ul '||p_id_categorie||' nu a fost gasita');
END;
/

-- Call for category 6 (Machiaj / Make-up). Expected:
--   product 7  -> (1+2) * 65 = 195 RON
--   product 11 -> (2+3) * 45 = 225 RON
--   product 13 ->   1   * 95 =  95 RON
BEGIN
   EX6_COLECTII(6);
END;
/
```

**Output** for category 6 (*Machiaj*, make-up):

```text
Afisare pentru categoria: MACHIAJ
ID Produs: 7 | Venit din comenzi prioritare: 195 RON
ID Produs: 11 | Venit din comenzi prioritare: 225 RON
ID Produs: 13 | Venit din comenzi prioritare: 95 RON
```

Check: product 7 costs 65 RON and is in 2 priority orders (quantities 1 and 2), so (1+2)·65 = **195**. Product 11 costs 45 RON with quantities 2 and 3, so (2+3)·45 = **225**. Product 13 costs 95 RON with quantity 1, so **95**.

<p align="center"><img src="exercises/06_collections/screenshots/04_call_output.png" alt="Exercise 6 output" width="75%"></p>

<details>
<summary><b>More screenshots</b></summary>

**Code and output (SQL Developer)**

<img src="exercises/06_collections/screenshots/01_code_and_output.png" alt="Code and output (SQL Developer)">

**Code and output (SQL Developer)**

<img src="exercises/06_collections/screenshots/02_code_and_output.png" alt="Code and output (SQL Developer)">

**Code and output (SQL Developer)**

<img src="exercises/06_collections/screenshots/03_code_and_output.png" alt="Code and output (SQL Developer)">

**Calling the subprogram and its output**

<img src="exercises/06_collections/screenshots/04_call_output.png" alt="Calling the subprogram and its output">


</details>

## 7. Stored procedure with two dependent cursors

> **Requirement:** Describe in natural language a problem solved by an independent stored subprogram that uses 2 different cursor types, one of them a parameterized cursor that depends on the other. Call the subprogram.

**Problem.** For a given **payment method**, the subprogram uses a **non-parameterized cursor** to walk through every **shipping company** that has orders paid with that method. For each company it opens a **parameterized cursor**, which depends on the first one, over the orders shipped by that company and paid with that method.

For **each order** it computes:
- the number of distinct products;
- the total number of images of those products;
- the total size of those images, in MB.

For **each shipping company** it computes and prints:
- the total number of orders;
- the total value of the goods;
- the total shipping cost;
- the total image data volume.

At the end the subprogram prints a summary for each shipping company and each order.

📄 Script: [`exercises/07_cursors/07_cursors.sql`](exercises/07_cursors/07_cursors.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE EX7_CURSOARE (p_id_metoda_plata IN NUMBER) IS
    CURSOR c_firme_transport IS
        SELECT DISTINCT t.id_transport, t.firma, t.cost FROM TRANSPORT t
        JOIN COMANDA c ON t.id_transport = c.id_transport WHERE c.id_plata = p_id_metoda_plata;
    CURSOR c_comenzi_detaliate (cp_id_transp NUMBER, cp_id_metoda NUMBER) IS
        SELECT c.id_comanda, SUM(pc.cantitate * pc.pret_vanzare) as valoare_comanda FROM COMANDA c
        JOIN PRODUS_COMANDA pc ON c.id_comanda = pc.id_comanda
        WHERE c.id_transport = cp_id_transp AND c.id_plata = cp_id_metoda
        GROUP BY c.id_comanda;
    v_nume_metoda MOD_PLATA.nume_metoda%TYPE;
    v_nr_produse_dist NUMBER;
    v_nr_imagini_tot NUMBER;
    v_dimensiune_colet NUMBER(15, 2);
    v_f_total_comenzi NUMBER;
    v_f_valoare_marfa NUMBER(15, 2);
    v_f_cost_transport NUMBER(15, 2);
    v_f_volum_date NUMBER(15, 2);

BEGIN
    SELECT nume_metoda INTO v_nume_metoda 
    FROM MOD_PLATA 
    WHERE id_plata = p_id_metoda_plata;
    DBMS_OUTPUT.PUT_LINE('Metoda de plata: ' || v_nume_metoda);
    FOR r_f IN c_firme_transport LOOP
        v_f_total_comenzi := 0;
        v_f_valoare_marfa := 0;
        v_f_volum_date := 0;
        DBMS_OUTPUT.PUT_LINE('Firma Transport: ' || r_f.firma);
        FOR r_c IN c_comenzi_detaliate(r_f.id_transport, p_id_metoda_plata) LOOP
            SELECT COUNT(DISTINCT pc.id_produs),COUNT(ip.id_imagine),NVL(SUM(ip.dimensiune), 0)
            INTO v_nr_produse_dist, v_nr_imagini_tot, v_dimensiune_colet FROM PRODUS_COMANDA pc
            LEFT JOIN IMAGINE_PRODUS ip ON pc.id_produs = ip.id_produs WHERE pc.id_comanda = r_c.id_comanda;
            DBMS_OUTPUT.PUT_LINE('Comanda: ' || r_c.id_comanda);
            DBMS_OUTPUT.PUT_LINE('    -Produse diferite: ' || v_nr_produse_dist);
            DBMS_OUTPUT.PUT_LINE('    -Total imagini: ' || v_nr_imagini_tot);
            DBMS_OUTPUT.PUT_LINE('    -Marime imagini: ' || v_dimensiune_colet || ' MB');
            v_f_total_comenzi := v_f_total_comenzi + 1;
            v_f_valoare_marfa := v_f_valoare_marfa + r_c.valoare_comanda;
            v_f_volum_date := v_f_volum_date + v_dimensiune_colet;
        END LOOP;
        v_f_cost_transport := v_f_total_comenzi * r_f.cost;
        DBMS_OUTPUT.PUT_LINE('Rezumat pentru firma: '||r_f.firma);
        DBMS_OUTPUT.PUT_LINE('    -Numar total comenzi: ' || v_f_total_comenzi);
        DBMS_OUTPUT.PUT_LINE('    -Valoare totala marfa: ' || v_f_valoare_marfa || ' RON');
        DBMS_OUTPUT.PUT_LINE('    -Cost total transport: ' || v_f_cost_transport || ' RON');
        DBMS_OUTPUT.PUT_LINE('    -Volum total date imagini: ' || v_f_volum_date || ' MB');
    END LOOP;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Metoda de plata specificata nu exista');
END;
/
-- Call for payment method 2 (Ramburs / cash on delivery)
BEGIN
  EX7_CURSOARE(2);
END;
/
```

**Output** for payment method 2 (*Ramburs*, cash on delivery):

```text
Metoda de plata: Ramburs
Firma Transport: Sameday
Comanda: 2
    -Produse diferite: 2
    -Total imagini: 2
    -Marime imagini: 1.7 MB
Comanda: 8
    -Produse diferite: 1
    -Total imagini: 0
    -Marime imagini: 0 MB
Comanda: 10
    -Produse diferite: 2
    -Total imagini: 2
    -Marime imagini: 2.9 MB
Rezumat pentru firma: Sameday
    -Numar total comenzi: 3
    -Valoare totala marfa: 6018.9 RON
    -Cost total transport: 45 RON
    -Volum total date imagini: 4.6 MB
```

<p align="center"><img src="exercises/07_cursors/screenshots/04_call_output.png" alt="Exercise 7 output" width="75%"></p>

<details>
<summary><b>More screenshots</b></summary>

**Code and output (SQL Developer)**

<img src="exercises/07_cursors/screenshots/01_code_and_output.png" alt="Code and output (SQL Developer)">

**Procedure code (continued)**

<img src="exercises/07_cursors/screenshots/02_code.png" alt="Procedure code (continued)">

**Exception handling and call**

<img src="exercises/07_cursors/screenshots/03_code.png" alt="Exception handling and call">

**Calling the subprogram and its output**

<img src="exercises/07_cursors/screenshots/04_call_output.png" alt="Calling the subprogram and its output">


</details>

## 8. Stored function with exception handling

> **Requirement:** Describe in natural language a problem solved by an independent stored **function** that uses 3 of the tables in a **single SQL statement**. Handle every exception that can occur, including the predefined `NO_DATA_FOUND` and `TOO_MANY_ROWS`. Call the subprogram so that every handled case is shown.

**Problem.** Write a function that returns the **average sales value relative to the number of catalogue images** for a given customer (identified by a contact: e-mail or phone) and a given category:

$$\text{indicator} = \frac{\text{total spent in the category}}{\text{distinct products} \times \text{total images}}$$

The analysis applies only to customers **registered for at least 6 months**. If the amount spent in the category is **below 100 RON**, the data is not taken into account.

| Case | Exception | Return value |
|---|---|---:|
| Contact or category not found | `NO_DATA_FOUND` | `-1` |
| The contact is shared by several customers | `TOO_MANY_ROWS` | `-2` |
| The customer bought nothing in the category | `ZERO_DIVIDE` | `0` |
| Customer registered less than 6 months ago | `e_client_nou` (custom) | `-3` |
| Amount spent below 100 RON | `e_suma_mica` (custom) | `-4` |
| Any other error | `OTHERS` | `-5` |

📄 Script: [`exercises/08_function_exceptions/08_function_exceptions.sql`](exercises/08_function_exceptions/08_function_exceptions.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE FUNCTION EX8_EXCEPTII (
    p_contact VARCHAR2,
    p_nume_categorie VARCHAR2
) RETURN NUMBER IS
    v_id_client CLIENT.id_client%TYPE;
    v_data_reg DATE;
    v_id_cat CATEGORIE.id_categorie%TYPE;
    v_suma_totala NUMBER := 0;
    v_produse_unice NUMBER := 0;
    v_nr_imagini NUMBER := 0;
    v_indicator NUMBER := 0;
    e_client_nou EXCEPTION;
    e_suma_mica EXCEPTION;
BEGIN
    SELECT cl.id_client, cl.data_inregistrare INTO v_id_client, v_data_reg FROM CONTACT con
    JOIN CLIENT cl ON con.id_client = cl.id_client WHERE con.valoare = p_contact;
    IF v_data_reg > ADD_MONTHS(SYSDATE, -6) THEN
        RAISE e_client_nou;
    END IF;
    SELECT id_categorie INTO v_id_cat FROM CATEGORIE WHERE nume = p_nume_categorie;
    SELECT SUM(pc.cantitate * pc.pret_vanzare), COUNT(DISTINCT pc.id_produs), COUNT(ip.id_imagine)
    INTO v_suma_totala, v_produse_unice, v_nr_imagini FROM CLIENT cl
    JOIN COMANDA c ON cl.id_client = c.id_client
    JOIN PRODUS_COMANDA pc ON c.id_comanda = pc.id_comanda
    JOIN PRODUS p ON pc.id_produs = p.id_produs
    LEFT JOIN IMAGINE_PRODUS ip ON p.id_produs = ip.id_produs
    WHERE cl.id_client = v_id_client AND p.id_categorie = v_id_cat;
    IF v_suma_totala IS NULL OR v_produse_unice = 0 THEN
        RAISE ZERO_DIVIDE;
    END IF;
    IF v_suma_totala < 100 THEN
        RAISE e_suma_mica;
    END IF;
    IF v_nr_imagini = 0 THEN
        v_nr_imagini := 1; 
    END IF;
    v_indicator := v_suma_totala / (v_produse_unice * v_nr_imagini);
    RETURN ROUND(v_indicator, 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nu am putut gasi clientul sau categoria solicitata');
        RETURN -1;
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Acest contact este utilizat de mai multi utilizatori');
        RETURN -2;
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('Clientul nu a cumparat nimic din categoria ' || p_nume_categorie);
        RETURN 0;
    WHEN e_client_nou THEN
        DBMS_OUTPUT.PUT_LINE('Clientul este prea nou (sub 6 luni) pentru acest tip de audit');
        RETURN -3;
    WHEN e_suma_mica THEN
        DBMS_OUTPUT.PUT_LINE('Valoarea cumparaturilor (' || v_suma_totala || ') este sub pragul de 100 RON');
        RETURN -4;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Alta eroare ' || SQLERRM);
        RETURN -5;
END;
/

SET SERVEROUTPUT ON;
-- Test block: triggers every handled case, then rolls everything back.
DECLARE
    v_rezultat NUMBER;
    v_id_nou_con NUMBER;
    v_id_nou_cli NUMBER := 999;
BEGIN
    -- duplicate e-mail (shared by two clients) -> TOO_MANY_ROWS
    SELECT MAX(id_contact) + 1 INTO v_id_nou_con FROM CONTACT;
    BEGIN
        INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status)
        VALUES (v_id_nou_con, 2, 'Email', 'ion.habeanu@gmail.com', 'activ');
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    -- freshly registered client -> E_CLIENT_NOU
    BEGIN
        INSERT INTO CLIENT (id_client, nume, prenume, parola, data_inregistrare)
        VALUES (v_id_nou_cli, 'Ionescu', 'Vlad', 'pass123', SYSDATE);

        INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status)
        VALUES (v_id_nou_con + 1, v_id_nou_cli, 'Email', 'vlad.nou@test.com', 'activ');
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    DBMS_OUTPUT.PUT_LINE('1. Caz OK (Telefon unic):');
    v_rezultat := EX8_EXCEPTII('0722111222', 'Incaltaminte');
    IF v_rezultat > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Rezultat indicator: ' || v_rezultat);
    END IF;

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '2. Caz TOO_MANY_ROWS (Email duplicat):');
    v_rezultat := EX8_EXCEPTII('ion.habeanu@gmail.com', 'Incaltaminte');

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '3. Caz ZERO_DIVIDE (Nicio achizitie):');
    v_rezultat := EX8_EXCEPTII('0744555666', 'Laptopuri');

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '4. Caz NO_DATA_FOUND (Contact inexistent):');
    v_rezultat := EX8_EXCEPTII('fantoma@test.com', 'Telefoane');

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '5. Caz E_SUMA_MICA (Suma < 100):');
    v_rezultat := EX8_EXCEPTII('0755666777', 'Machiaj');

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '6. Caz E_CLIENT_NOU (Inregistrat recent):');
    v_rezultat := EX8_EXCEPTII('vlad.nou@test.com', 'Telefoane');
    ROLLBACK;
END;
/
```

**Output:**

```text
1. Caz OK (Telefon unic):
Rezultat indicator: 242.5

2. Caz TOO_MANY_ROWS (Email duplicat):
Acest contact este utilizat de mai multi utilizatori

3. Caz ZERO_DIVIDE (Nicio achizitie):
Clientul nu a cumparat nimic din categoria Laptopuri

4. Caz NO_DATA_FOUND (Contact inexistent):
Nu am putut gasi clientul sau categoria solicitata

5. Caz E_SUMA_MICA (Suma < 100):
Valoarea cumparaturilor (65) este sub pragul de 100 RON

6. Caz E_CLIENT_NOU (Inregistrat recent):
Clientul este prea nou (sub 6 luni) pentru acest tip de audit
```

Check for case 1: customer *Ion Habeanu* bought Nike Air Force 1 (549.99) and Adidas Stan Smith (420.00) in the footwear category, with 2 distinct products and 2 images, so 969.99 / (2 · 2) ≈ **242.5**.

<p align="center"><img src="exercises/08_function_exceptions/screenshots/04_test_output.png" alt="Exercise 8 output" width="75%"></p>

<details>
<summary><b>More screenshots</b></summary>

**Function code**

<img src="exercises/08_function_exceptions/screenshots/01_function_code.png" alt="Function code">

**Exception handlers**

<img src="exercises/08_function_exceptions/screenshots/02_exception_handlers.png" alt="Exception handlers">

**Test block**

<img src="exercises/08_function_exceptions/screenshots/03_test_block.png" alt="Test block">

**Test output**

<img src="exercises/08_function_exceptions/screenshots/04_test_output.png" alt="Test output">


</details>

## 9. Stored procedure with user-defined exceptions

> **Requirement:** Describe in natural language a problem solved by an independent stored **procedure** with at least 2 parameters that uses 5 of the tables in a **single SQL statement**. Define at least 2 custom exceptions, other than the system-defined ones. Call the subprogram so that every defined and handled case is shown.

**Problem.** The procedure receives a **customer's e-mail address** and a **manufacturer's name**. It computes the total value of the products the customer bought from that manufacturer, based on the existing orders, and checks for operational or financial risks. The main query joins **CONTACT, CLIENT, COMANDA, PRODUS_COMANDA, PRODUS and PRODUCATOR**.

| Situation | Exception |
|---|---|
| The e-mail does not exist | `NO_DATA_FOUND` |
| The e-mail belongs to several customers | `TOO_MANY_ROWS` |
| The manufacturer does not exist | `e_brand_invalid` (custom) |
| The customer bought nothing from that manufacturer | `e_fara_achizitii` (custom) |
| At least one purchased product has stock below 10 | `e_risc_stoc` (custom) |
| Total value below 500 RON | `e_suma_mica` (custom) |

📄 Script: [`exercises/09_procedure_exceptions/09_procedure_exceptions.sql`](exercises/09_procedure_exceptions/09_procedure_exceptions.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE EX9_EXCEPTII(
    p_email VARCHAR2,
    p_nume_brand VARCHAR2
) IS
    v_id_client CLIENT.id_client%TYPE;
    v_id_brand PRODUCATOR.id_producator%TYPE;
    v_suma_totala NUMBER(15, 2) := 0;
    v_stoc_minim NUMBER := 0;
    e_brand_invalid EXCEPTION;
    e_fara_achizitii EXCEPTION;
    e_risc_stoc EXCEPTION;
    e_suma_mica EXCEPTION;
BEGIN
    SELECT id_client INTO v_id_client FROM CONTACT
    WHERE valoare = p_email AND tip = 'Email';
    BEGIN
        SELECT id_producator INTO v_id_brand FROM PRODUCATOR
        WHERE UPPER(nume) = UPPER(p_nume_brand);
    EXCEPTION WHEN NO_DATA_FOUND THEN RAISE e_brand_invalid;
    END;
    SELECT SUM(pc.cantitate * pc.pret_vanzare), MIN(p.stoc)
    INTO v_suma_totala, v_stoc_minim FROM CONTACT con
    JOIN CLIENT cl ON con.id_client = cl.id_client
    JOIN COMANDA c ON cl.id_client = c.id_client
    JOIN PRODUS_COMANDA pc ON c.id_comanda = pc.id_comanda
    JOIN PRODUS p ON pc.id_produs = p.id_produs
    JOIN PRODUCATOR pr ON p.id_producator = pr.id_producator
    WHERE con.valoare = p_email  AND pr.id_producator = v_id_brand;
    IF v_suma_totala IS NULL OR v_suma_totala = 0 THEN RAISE e_fara_achizitii;
    END IF;
    IF v_stoc_minim < 10 THEN RAISE e_risc_stoc;
    END IF;
    IF v_suma_totala < 500 THEN RAISE e_suma_mica;
    END IF;
    DBMS_OUTPUT.PUT_LINE('Merge pentru brandul ' || p_nume_brand);
    DBMS_OUTPUT.PUT_LINE('Suma totala: ' || v_suma_totala || ' RON');
    DBMS_OUTPUT.PUT_LINE('Stoc minim: ' || v_stoc_minim);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Email-ul '|| p_email||' nu exista');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Email-ul '|| p_email || ' este asociat mai multor clienti');
    WHEN e_brand_invalid THEN
        DBMS_OUTPUT.PUT_LINE('Producatorul '||p_nume_brand||' nu a fost gasit');
    WHEN e_fara_achizitii THEN
        DBMS_OUTPUT.PUT_LINE('Clientul nu are achizitii de la brandul ' || p_nume_brand);
    WHEN e_risc_stoc THEN
        DBMS_OUTPUT.PUT_LINE('Risc de stoc critic detectat (sub 10)');
    WHEN e_suma_mica THEN
        DBMS_OUTPUT.PUT_LINE('Valoarea totala ('||v_suma_totala||') este sub 500 RON.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Alta eroare'||SQLERRM);
END;
/

SET SERVEROUTPUT ON;
DECLARE
    v_id_dup NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('1. Caz ok');
    EX9_EXCEPTII('elena.radu@gmail.com', 'Apple Inc.');
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '2. Caz TOO_MANY_ROWS');
    SELECT MAX(id_contact) + 1 INTO v_id_dup FROM CONTACT;
    INSERT INTO CONTACT (id_contact, id_client, tip, valoare, status) 
    VALUES (v_id_dup, 2, 'Email', 'ion.habeanu@gmail.com', 'activ');
    EX9_EXCEPTII('ion.habeanu@gmail.com', 'Nike Inc.');
    DELETE FROM CONTACT WHERE id_contact = v_id_dup;
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '3. Caz NO_DATA_FOUND');
    EX9_EXCEPTII('fals@test.ro', 'Nike Inc.');
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '4. Caz E_BRAND_INVALID');
    EX9_EXCEPTII('elena.radu@gmail.com', 'Brand Inexistent');
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '5. Caz E_RISC_STOC');
    UPDATE PRODUS SET stoc = 5 WHERE id_produs = 6;
    EX9_EXCEPTII('ion.habeanu@gmail.com', 'Nike Inc.');
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE(CHR(10) || '6. Caz E_SUMA_MICA');
    EX9_EXCEPTII('maria.ionanascu@yahoo.com', 'L Oreal');
END;
/
```

**Output:**

```text
1. Caz ok
Merge pentru brandul Apple Inc.
Suma totala: 5499 RON
Stoc minim: 50

2. Caz TOO_MANY_ROWS
Email-ul ion.habeanu@gmail.com este asociat mai multor clienti

3. Caz NO_DATA_FOUND
Email-ul fals@test.ro nu exista

4. Caz E_BRAND_INVALID
Producatorul Brand Inexistent nu a fost gasit

5. Caz E_RISC_STOC
Risc de stoc critic detectat (sub 10)

6. Caz E_SUMA_MICA
Valoarea totala (65) este sub 500 RON.
```

<p align="center"><img src="exercises/09_procedure_exceptions/screenshots/03_test_output.png" alt="Exercise 9 output" width="65%"></p>

<details>
<summary><b>More screenshots</b></summary>

**Procedure code**

<img src="exercises/09_procedure_exceptions/screenshots/01_procedure_code.png" alt="Procedure code">

**Exception handlers**

<img src="exercises/09_procedure_exceptions/screenshots/02_exception_handlers.png" alt="Exception handlers">

**Test output**

<img src="exercises/09_procedure_exceptions/screenshots/03_test_output.png" alt="Test output">


</details>

---

## 10. Statement-level DML trigger

> **Requirement:** Define a statement-level DML trigger and fire it.

**Problem.** Define a statement-level DML trigger on the **COMANDA** table that fires **before `UPDATE` or `DELETE`**, to prevent accidental changes to the shop's data.

- On **DELETE**, the trigger checks that at least **20 orders** exist. If there are fewer, the operation is stopped with a custom error.
- On **UPDATE**, it computes the total value of all products sold (across all orders). If this value is **above 8000 RON**, the user gets a warning.

📄 Script: [`exercises/10_dml_statement_trigger/10_dml_statement_trigger.sql`](exercises/10_dml_statement_trigger/10_dml_statement_trigger.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE TRIGGER EX10_LMDCOMANDA
BEFORE UPDATE OR DELETE ON COMANDA
DECLARE
    v_nr_total_comenzi NUMBER;
    v_valoare_totala_sistem NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_nr_total_comenzi FROM COMANDA;
    SELECT NVL(SUM(cantitate * pret_vanzare), 0)
    INTO v_valoare_totala_sistem FROM PRODUS_COMANDA;
    IF DELETING THEN
        IF v_nr_total_comenzi < 20 THEN
            RAISE_APPLICATION_ERROR(-20005, 'Este nevoie de minim 20 de comenzi pentru a permite stergerea. In prezent exista doar ' || v_nr_total_comenzi);
        END IF;
    END IF;

    IF UPDATING THEN
        IF v_valoare_totala_sistem > 8000 THEN
            DBMS_OUTPUT.PUT_LINE('Valoarea totala a produselor este prea ridicata (' || v_valoare_totala_sistem || ' RON)');
            DBMS_OUTPUT.PUT_LINE('Asigura-te ca modificarile sunt corecte!');
        END IF;
    END IF;
END;
/

-- Fires the DELETE branch: fewer than 20 orders exist -> ORA-20005
DELETE FROM COMANDA WHERE id_comanda = 4;

-- Fires the UPDATE branch: total sales value > 8000 RON -> warning message
UPDATE COMANDA SET status = 'procesata' WHERE id_comanda = 4;

-- Undo the demo update so the remaining scripts start from the same data
ROLLBACK;
```

**Result.** The `DELETE` is rejected because only 10 orders exist:

```text
ORA-20005: Este nevoie de minim 20 de comenzi pentru a permite stergerea. In prezent exista doar 10
ORA-06512: at "FLAVIUS_NOU.EX10_LMDCOMANDA", line 12
ORA-04088: error during execution of trigger 'FLAVIUS_NOU.EX10_LMDCOMANDA'
```

The `UPDATE` goes through, but prints a warning:

```text
Valoarea totala a produselor este prea ridicata (10071.87 RON)
Asigura-te ca modificarile sunt corecte!

1 row updated.
```

<p align="center">
  <img src="exercises/10_dml_statement_trigger/screenshots/02_delete_rejected.png" alt="DELETE rejected" width="70%"><br>
  <img src="exercises/10_dml_statement_trigger/screenshots/03_update_warning.png" alt="UPDATE warning" width="45%">
</p>

<details>
<summary><b>More screenshots</b></summary>

**Trigger EX10_LMDCOMANDA**

<img src="exercises/10_dml_statement_trigger/screenshots/01_trigger.png" alt="Trigger EX10_LMDCOMANDA">

**Delete rejected**

<img src="exercises/10_dml_statement_trigger/screenshots/02_delete_rejected.png" alt="Delete rejected">

**Update warning**

<img src="exercises/10_dml_statement_trigger/screenshots/03_update_warning.png" alt="Update warning">


</details>

## 11. Row-level DML trigger

> **Requirement:** Define a row-level DML trigger and fire it.

**Problem.** Define a row-level DML trigger on **PRODUS_COMANDA** that fires **before `INSERT` or `UPDATE`**.

- When a product is added to an order, the trigger checks the product's current stock in **PRODUS**. If the requested quantity exceeds the stock, the operation is cancelled with an error.
- On **UPDATE**, the stock check and the stock change use the **difference between the new and the old quantity**, so the stock is adjusted correctly whichever way the quantity changes.
- If the stock drops **below 5 units** after the change, the user is warned that the product needs restocking.
- The trigger also makes sure the sale price is **not below 90% of the list price** in PRODUS, which prevents discounts above 10% without approval. If this rule is broken, the operation is cancelled with an error.

📄 Script: [`exercises/11_dml_row_trigger/11_dml_row_trigger.sql`](exercises/11_dml_row_trigger/11_dml_row_trigger.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE TRIGGER EX11_TRIGGER_LMD_LINIE
BEFORE INSERT OR UPDATE ON PRODUS_COMANDA
FOR EACH ROW
DECLARE
    v_stoc_existent NUMBER;
    v_pret_catalog NUMBER(10, 2);
    v_variatie NUMBER;
    v_stoc_final NUMBER;
BEGIN
    SELECT stoc, pret INTO v_stoc_existent, v_pret_catalog
    FROM PRODUS
    WHERE id_produs = :NEW.id_produs;
    IF :NEW.pret_vanzare < (0.9 * v_pret_catalog) THEN
        RAISE_APPLICATION_ERROR(-20020, 'Pretul de ' || :NEW.pret_vanzare || 
            ' RON este prea mic. Pretul minim (90%) este ' || (0.9 * v_pret_catalog) || ' RON.');
    END IF;
    IF INSERTING THEN
        v_variatie := :NEW.cantitate;
    ELSE
        v_variatie := :NEW.cantitate - :OLD.cantitate;
    END IF;
    IF v_variatie > 0 AND v_variatie > v_stoc_existent THEN
        RAISE_APPLICATION_ERROR(-20021,
            'Stoc insuficient. Disponibil: ' || v_stoc_existent ||
            '. Necesar suplimentar: ' || v_variatie);
    END IF;
    UPDATE PRODUS
    SET stoc = stoc - v_variatie
    WHERE id_produs = :NEW.id_produs;
    v_stoc_final := v_stoc_existent - v_variatie;
    IF v_stoc_final < 5 THEN
        DBMS_OUTPUT.PUT_LINE(
            'Stoc mic pentru produsul ID ' || :NEW.id_produs ||
            '. Bucati ramase: ' || v_stoc_final
        );
    END IF;
END;
/

-- Example 1
-- Galaxy S24 Ultra (product 2) starts with stock 30.
-- We add 26 units of it to an order.
-- 4 units remain, so the "low stock (< 5)" warning is printed.
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare)
VALUES (1, 2, 26, 5200);

-- Example 2
-- Selling product 2 below 4680 RON (90% of the 5200 RON list price)
-- is rejected with error ORA-20020.
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare)
VALUES (4, 2, 1, 4000);

-- Example 3
-- Ordering more than the remaining stock -> error ORA-20021.
-- Only 4 units are left after Example 1, we try to sell 5.
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare)
VALUES (5, 2, 5, 5200);
ROLLBACK;

-- Example 4
-- Stock of product 2 is 30. The INSERT lowers it to 20.
-- The UPDATE raises the ordered quantity from 10 to 15,
-- so 5 more units are taken: 20 - 5 = 15.
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare)
VALUES (1, 2, 10, 5200);
UPDATE PRODUS_COMANDA
SET cantitate = 15
WHERE id_comanda = 1 AND id_produs = 2;
SELECT id_produs, stoc FROM PRODUS WHERE id_produs = 2;
ROLLBACK;

-- Example 5
-- Same as Example 4, but the ordered quantity decreases (10 -> 5),
-- so 5 units are returned to stock: 30 - 10 + 5 = 25.
INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare)
VALUES (1, 2, 10, 5200);
UPDATE PRODUS_COMANDA
SET cantitate = 5
WHERE id_comanda = 1 AND id_produs = 2;
SELECT id_produs, stoc FROM PRODUS WHERE id_produs = 2;
ROLLBACK;
```

**Results** (Galaxy S24 Ultra, product 2, list price 5200 RON, initial stock 30):

| # | Action | Result |
|---|---|---|
| 1 | Insert 26 units | Stock 30 → 4, warning `Stoc mic pentru produsul ID 2. Bucati ramase: 4` |
| 2 | Sell at 4000 RON | **ORA-20020**: `Pretul de 4000 RON este prea mic. Pretul minim (90%) este 4680 RON.` |
| 3 | Insert 5 more units | **ORA-20021**: `Stoc insuficient. Disponibil: 4. Necesar suplimentar: 5` |
| 4 | Insert 10, then update to 15 | Stock 30 → 20 → **15** |
| 5 | Insert 10, then update to 5 | Stock 30 → 20 → **25** |

<p align="center">
  <img src="exercises/11_dml_row_trigger/screenshots/02_example1_low_stock.png" alt="Example 1" width="48%">
  <img src="exercises/11_dml_row_trigger/screenshots/03_example2_price_too_low.png" alt="Example 2" width="48%">
</p>

<details>
<summary><b>More screenshots</b></summary>

**Trigger EX11_TRIGGER_LMD_LINIE**

<img src="exercises/11_dml_row_trigger/screenshots/01_trigger.png" alt="Trigger EX11_TRIGGER_LMD_LINIE">

**Example 1: low stock**

<img src="exercises/11_dml_row_trigger/screenshots/02_example1_low_stock.png" alt="Example 1: low stock">

**Example 2: price too low**

<img src="exercises/11_dml_row_trigger/screenshots/03_example2_price_too_low.png" alt="Example 2: price too low">

**Example 3: insufficient stock**

<img src="exercises/11_dml_row_trigger/screenshots/04_example3_insufficient_stock.png" alt="Example 3: insufficient stock">

**Example 4: update increase**

<img src="exercises/11_dml_row_trigger/screenshots/05_example4_update_increase.png" alt="Example 4: update increase">

**Example 4: stock result**

<img src="exercises/11_dml_row_trigger/screenshots/06_example4_stock_result.png" alt="Example 4: stock result">

**Example 5: update decrease**

<img src="exercises/11_dml_row_trigger/screenshots/07_example5_update_decrease.png" alt="Example 5: update decrease">

**Example 5: stock result**

<img src="exercises/11_dml_row_trigger/screenshots/08_example5_stock_result.png" alt="Example 5: stock result">


</details>

## 12. DDL trigger

> **Requirement:** Define a DDL trigger and fire it.

**Problem.** Define a DDL trigger that fires automatically on **`CREATE`, `ALTER` or `DROP`**.

- Every create, alter or drop operation is logged in a table called **`ISTORIC_MODIFICARI`** (change log), with the operation type, the name and type of the object, the user, the date and the outcome (`PERMISA` = allowed / `RESPINSA` = rejected).
- `ALTER` or `DROP` on the triggers **`EX10_LMDCOMANDA`** and **`EX11_TRIGGER_LMD_LINIE`** (from exercises 10 and 11) is explicitly blocked. Any attempt is cancelled with an error and still recorded in the log.
- Changing or dropping the structure of the tables **COMANDA, PRODUS and PRODUS_COMANDA** is also blocked, to protect data integrity.

The trigger uses `PRAGMA AUTONOMOUS_TRANSACTION`, so a log row is committed **even when the DDL statement is rejected**.

📄 Script: [`exercises/12_ddl_trigger/12_ddl_trigger.sql`](exercises/12_ddl_trigger/12_ddl_trigger.sql)

```sql
SET SERVEROUTPUT ON;

CREATE TABLE ISTORIC_MODIFICARI (
    -- identity column: ids 1, 2, 3, ... are generated automatically
    id_log NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tip_operatie VARCHAR2(50),
    nume_obiect VARCHAR2(100),
    tip_obiect VARCHAR2(50),
    utilizator VARCHAR2(50),
    data_operatie DATE,
    status_actiune VARCHAR2(20)
);
CREATE OR REPLACE TRIGGER EX12_TRIGGER_LDD
BEFORE CREATE OR ALTER OR DROP ON SCHEMA
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_eveniment VARCHAR2(50) := SYSEVENT;
    v_nume_obj VARCHAR2(100) := DICTIONARY_OBJ_NAME;
    v_tip_obj VARCHAR2(50) := DICTIONARY_OBJ_TYPE;
    v_utilizator VARCHAR2(50) := USER;
    v_status VARCHAR2(20) := 'PERMISA';
BEGIN
    IF v_eveniment IN ('DROP', 'ALTER') THEN
        IF (v_nume_obj IN ('EX10_LMDCOMANDA', 'EX11_TRIGGER_LMD_LINIE') AND v_tip_obj = 'TRIGGER')
           OR 
           (v_nume_obj IN ('COMANDA', 'PRODUS', 'PRODUS_COMANDA') AND v_tip_obj = 'TABLE') 
        THEN
            v_status := 'RESPINSA';
        END IF;
    END IF;
    INSERT INTO ISTORIC_MODIFICARI (tip_operatie, nume_obiect, tip_obiect, utilizator, data_operatie, status_actiune)
    VALUES (v_eveniment, v_nume_obj, v_tip_obj, v_utilizator, SYSDATE, v_status);
    COMMIT;
    IF v_status = 'RESPINSA' THEN
        RAISE_APPLICATION_ERROR(-20045, 'Obiectul ' || v_nume_obj || ' este protejat');
    END IF;
END;
/

-- Example 1 (allowed)
CREATE TABLE TABEL_TEST (id NUMBER);
-- The log gets a "PERMISA" (allowed) entry
SELECT * FROM ISTORIC_MODIFICARI;

-- Example 2 (DROP rejected)
DROP TABLE PRODUS;
-- Raises ORA-20045, but the "RESPINSA" (rejected) entry stays in the log
SELECT * FROM ISTORIC_MODIFICARI;

-- Example 3 (ALTER rejected)
ALTER TRIGGER EX11_TRIGGER_LMD_LINIE DISABLE;
SELECT * FROM ISTORIC_MODIFICARI;
```

**Results:**

```text
DROP TABLE PRODUS
ORA-04088: error during execution of trigger 'FLAVIUS.EX12_TRIGGER_LDD'
ORA-00604: error occurred at recursive SQL level 1
ORA-20045: Obiectul PRODUS este protejat

ALTER TRIGGER EX11_TRIGGER_LMD_LINIE DISABLE
ORA-20045: Obiectul EX11_TRIGGER_LMD_LINIE este protejat
```

Final contents of `ISTORIC_MODIFICARI`:

<p align="center"><img src="exercises/12_ddl_trigger/screenshots/08_example3_log.png" alt="Change log table" width="75%"></p>

<details>
<summary><b>More screenshots</b></summary>

**CREATE TABLE ISTORIC_MODIFICARI**

<img src="exercises/12_ddl_trigger/screenshots/01_log_table.png" alt="CREATE TABLE ISTORIC_MODIFICARI">

**Trigger EX12_TRIGGER_LDD**

<img src="exercises/12_ddl_trigger/screenshots/02_trigger.png" alt="Trigger EX12_TRIGGER_LDD">

**Example 1: create**

<img src="exercises/12_ddl_trigger/screenshots/03_example1_create.png" alt="Example 1: create">

**Example 1: log**

<img src="exercises/12_ddl_trigger/screenshots/04_example1_log.png" alt="Example 1: log">

**Example 2: drop rejected**

<img src="exercises/12_ddl_trigger/screenshots/05_example2_drop_rejected.png" alt="Example 2: drop rejected">

**Example 2: log**

<img src="exercises/12_ddl_trigger/screenshots/06_example2_log.png" alt="Example 2: log">

**Example 3: alter rejected**

<img src="exercises/12_ddl_trigger/screenshots/07_example3_alter_rejected.png" alt="Example 3: alter rejected">

**Example 3: log**

<img src="exercises/12_ddl_trigger/screenshots/08_example3_log.png" alt="Example 3: log">


</details>

---

## 13. Package for an integrated workflow

> **Requirement:** Describe in natural language a problem solved by a **package** that includes complex data types and the objects needed for an integrated workflow specific to this database (at least 2 data types, 2 functions and 2 procedures).

**Problem.** Define a package that manages **order processing and customer loyalty**. The package includes complex data types for one product in an order (product ID, quantity, unit price) and for a collection of products that belong to an order.

It provides functions to **check stock availability**, **validate orders** and **compute the total value of an order**. Another function computes a customer's **loyalty points**, based only on **delivered** orders:

$$\text{points} = \left\lfloor \frac{\text{total value}}{10} \right\rfloor$$

Procedures handle **registering and processing orders** (adding the products to the order and updating stock) and **recalculating an order's value** after quantities change. A last procedure gives every customer a **loyalty rank**: **GOLD** for 100 points or more, **SILVER** for 50 to 99 points, and **BRONZE** otherwise.

| Kind | Name | Description |
|---|---|---|
| Type | `t_produs_item` | `RECORD` (product ID, quantity, unit price) |
| Type | `t_colectie_produse` | nested table of `t_produs_item` (the "shopping cart") |
| Function | `fn_verificare_stoc` | is there enough stock for a product? |
| Function | `fn_validare_comanda` | does the order exist? |
| Function | `fn_calcul_valoare_comanda` | total value of a cart |
| Function | `fn_calcul_puncte_loialitate` | loyalty points from delivered orders |
| Procedure | `pr_inregistrare_procesare_comanda` | validates stock, creates the order and its lines, updates stock |
| Procedure | `pr_recalculare_valoare_comanda` | recalculates and prints an order's value |
| Procedure | `pr_afisare_status_clienti` | prints every customer's points and rank |

📄 Script: [`exercises/13_package/13_package.sql`](exercises/13_package/13_package.sql)

```sql
SET SERVEROUTPUT ON;

CREATE OR REPLACE PACKAGE EX13_PACKAGE AS
    TYPE t_produs_item IS RECORD (
        id_produs NUMBER,
        cantitate NUMBER,
        pret_unitar NUMBER(10, 2)
    );
    TYPE t_colectie_produse IS TABLE OF t_produs_item;
    FUNCTION fn_verificare_stoc(p_id_produs NUMBER, p_cantitate NUMBER) RETURN BOOLEAN;
    FUNCTION fn_validare_comanda(p_id_comanda NUMBER) RETURN BOOLEAN;
    FUNCTION fn_calcul_valoare_comanda(p_produse t_colectie_produse) RETURN NUMBER;
    FUNCTION fn_calcul_puncte_loialitate(p_id_client NUMBER) RETURN NUMBER;
    PROCEDURE pr_inregistrare_procesare_comanda(
        p_id_client NUMBER, 
        p_id_adresa NUMBER, 
        p_id_transport NUMBER,
        p_id_plata NUMBER,
        p_produse t_colectie_produse
    );
    PROCEDURE pr_recalculare_valoare_comanda(p_id_comanda NUMBER);
    PROCEDURE pr_afisare_status_clienti;
END EX13_PACKAGE;
/
CREATE OR REPLACE PACKAGE BODY EX13_PACKAGE AS
    FUNCTION fn_verificare_stoc(p_id_produs NUMBER, p_cantitate NUMBER) RETURN BOOLEAN IS
        v_stoc NUMBER;
    BEGIN
        SELECT stoc INTO v_stoc FROM PRODUS WHERE id_produs = p_id_produs;
        RETURN v_stoc >= p_cantitate;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN FALSE;
    END fn_verificare_stoc;

    FUNCTION fn_validare_comanda(p_id_comanda NUMBER) RETURN BOOLEAN IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM COMANDA WHERE id_comanda = p_id_comanda;
        RETURN v_count > 0;
    END fn_validare_comanda;
    FUNCTION fn_calcul_valoare_comanda(p_produse t_colectie_produse) RETURN NUMBER IS
        v_total NUMBER := 0;
        v_idx NUMBER;
    BEGIN
        v_idx := p_produse.FIRST;
        WHILE v_idx IS NOT NULL LOOP
            v_total := v_total + (p_produse(v_idx).pret_unitar * p_produse(v_idx).cantitate);
            v_idx := p_produse.NEXT(v_idx);
        END LOOP;
        RETURN v_total;
    END fn_calcul_valoare_comanda;

    FUNCTION fn_calcul_puncte_loialitate(p_id_client NUMBER) RETURN NUMBER IS
        v_total_incasat NUMBER;
    BEGIN
        SELECT SUM(pc.cantitate * pc.pret_vanzare)
        INTO v_total_incasat
        FROM PRODUS_COMANDA pc
        JOIN COMANDA c ON pc.id_comanda = c.id_comanda
        WHERE c.id_client = p_id_client AND c.status = 'livrata';
        RETURN FLOOR(NVL(v_total_incasat, 0) / 10);
    END fn_calcul_puncte_loialitate;
    PROCEDURE pr_inregistrare_procesare_comanda(
        p_id_client NUMBER, 
        p_id_adresa NUMBER, 
        p_id_transport NUMBER,
        p_id_plata NUMBER,
        p_produse t_colectie_produse
    ) IS
        v_id_comanda_noua NUMBER;
        v_idx NUMBER;
    BEGIN
        v_idx := p_produse.FIRST;
        WHILE v_idx IS NOT NULL LOOP
            IF NOT fn_verificare_stoc(p_produse(v_idx).id_produs, p_produse(v_idx).cantitate) THEN
                RAISE_APPLICATION_ERROR(-20101, 'Stoc insuficient pentru produsul ID: ' || p_produse(v_idx).id_produs);
            END IF;
            v_idx := p_produse.NEXT(v_idx);
        END LOOP;
        SELECT NVL(MAX(id_comanda), 0) + 1 INTO v_id_comanda_noua FROM COMANDA;
        INSERT INTO COMANDA (id_comanda, id_client, id_adresa_liv, id_transport, id_plata, data, status)
        VALUES (v_id_comanda_noua, p_id_client, p_id_adresa, p_id_transport, p_id_plata, SYSDATE, 'plasata');
        v_idx := p_produse.FIRST;
        WHILE v_idx IS NOT NULL LOOP
            INSERT INTO PRODUS_COMANDA (id_comanda, id_produs, cantitate, pret_vanzare)
            VALUES (v_id_comanda_noua, p_produse(v_idx).id_produs, p_produse(v_idx).cantitate, p_produse(v_idx).pret_unitar);
            UPDATE PRODUS 
            SET stoc = stoc - p_produse(v_idx).cantitate 
            WHERE id_produs = p_produse(v_idx).id_produs;
            v_idx := p_produse.NEXT(v_idx);
        END LOOP;
    END pr_inregistrare_procesare_comanda;
    PROCEDURE pr_recalculare_valoare_comanda(p_id_comanda NUMBER) IS
        v_total_nou NUMBER;
    BEGIN
        SELECT SUM(cantitate * pret_vanzare) INTO v_total_nou
        FROM PRODUS_COMANDA
        WHERE id_comanda = p_id_comanda;
        DBMS_OUTPUT.PUT_LINE('Valoarea recalculata a comenzii ' || p_id_comanda || ' este: ' || NVL(v_total_nou, 0));
    END pr_recalculare_valoare_comanda;
    PROCEDURE pr_afisare_status_clienti IS
        v_puncte NUMBER;
        v_rang VARCHAR2(20);
    BEGIN
        FOR r_client IN (SELECT id_client, nume, prenume FROM CLIENT) LOOP
            v_puncte := fn_calcul_puncte_loialitate(r_client.id_client);
            IF v_puncte >= 100 THEN v_rang := 'GOLD';
            ELSIF v_puncte >= 50 THEN v_rang := 'SILVER';
            ELSE v_rang := 'BRONZE';
            END IF;
            DBMS_OUTPUT.PUT_LINE('Client: ' || r_client.prenume || ' ' || r_client.nume || 
                                 ' | Puncte: ' || v_puncte || ' | Rang: ' || v_rang);
        END LOOP;
    END pr_afisare_status_clienti;
END EX13_PACKAGE;
/
SET SERVEROUTPUT ON;
DECLARE
    v_cos EX13_PACKAGE.t_colectie_produse := EX13_PACKAGE.t_colectie_produse();
    v_id_nou NUMBER;
BEGIN
    v_cos.EXTEND(2);
    v_cos(1).id_produs := 1;
    v_cos(1).cantitate := 1;
    v_cos(1).pret_unitar := 5500;
    v_cos(2).id_produs := 2; 
    v_cos(2).cantitate := 1; 
    v_cos(2).pret_unitar := 5200; 
    EX13_PACKAGE.pr_inregistrare_procesare_comanda(1, 1, 1, 1, v_cos);
    SELECT MAX(id_comanda) INTO v_id_nou FROM COMANDA WHERE id_client = 1;
    EX13_PACKAGE.pr_recalculare_valoare_comanda(v_id_nou);
    UPDATE COMANDA SET status = 'livrata' WHERE id_comanda = v_id_nou;
    EX13_PACKAGE.pr_afisare_status_clienti;
    COMMIT;
END;
/
```

**Output:**

```text
Valoarea recalculata a comenzii 14 este: 10700
Client: Ion Habeanu | Puncte: 2182 | Rang: GOLD
Client: Maria Ionanascu | Puncte: 0 | Rang: BRONZE
Client: Ana Dumitrascu | Puncte: 107 | Rang: GOLD
Client: George Stanescu | Puncte: 109 | Rang: GOLD
Client: Elena Radu | Puncte: 0 | Rang: BRONZE
```

<p align="center"><img src="exercises/13_package/screenshots/05_run_output.png" alt="Exercise 13 output" width="65%"></p>

<details>
<summary><b>More screenshots</b></summary>

**Package specification**

<img src="exercises/13_package/screenshots/01_package_spec.png" alt="Package specification">

**Package body (part 1)**

<img src="exercises/13_package/screenshots/02_package_body_1.png" alt="Package body (part 1)">

**Package body (part 2)**

<img src="exercises/13_package/screenshots/03_package_body_2.png" alt="Package body (part 2)">

**Package body (part 3)**

<img src="exercises/13_package/screenshots/04_package_body_3.png" alt="Package body (part 3)">

**Test block and output**

<img src="exercises/13_package/screenshots/05_run_output.png" alt="Test block and output">


</details>

---

<p align="center">
  <a href="docs/Proiect-SGBD-Habeanu-Flavius-Stefan-RO.docx">
    <img src="https://img.shields.io/badge/OPEN%20THE%20FULL%20PROJECT%20DOCUMENT-Romanian%20version%20(.docx)-2B579A?style=for-the-badge&logo=microsoftword&logoColor=white" alt="Open the full project document (Romanian, .docx)" height="44">
  </a>
</p>
