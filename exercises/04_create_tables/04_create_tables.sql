-- ========================================================================
-- Exercise 4 - Create tables, constraints and integrity triggers
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- Creates the 12 tables of the schema with primary keys, foreign keys,
-- NOT NULL / UNIQUE / CHECK constraints, a function-based unique index
-- (only one main address per client) and two business-rule triggers:
--   * MODIFICARE_LIVRARE         - protects delivery addresses used by
--                                  orders that are no longer "plasata"
--   * BLOCARE_MODIFICARE_COMANDA - locks delivered / cancelled orders and
--                                  allows only status changes on processed ones
-- ========================================================================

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
