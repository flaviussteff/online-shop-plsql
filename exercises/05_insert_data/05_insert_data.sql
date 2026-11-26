-- ========================================================================
-- Exercise 5 - Populate the tables
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- Inserts coherent sample data: at least 5 rows for every independent
-- entity and at least 10 rows for every associative table.
--
-- Prerequisite: run 04_create_tables first.
-- ========================================================================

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
