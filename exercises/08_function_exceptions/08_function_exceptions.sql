-- ========================================================================
-- Exercise 8 - Stored function, 3 tables in one SQL statement, exception handling
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX8_EXCEPTII(p_contact, p_nume_categorie) returns the average spending of
-- a client in a category, weighted by catalog images:
--     total_spent / (distinct_products * number_of_images)
-- Handles NO_DATA_FOUND, TOO_MANY_ROWS, ZERO_DIVIDE, OTHERS and two
-- user-defined exceptions (E_CLIENT_NOU, E_SUMA_MICA).
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
