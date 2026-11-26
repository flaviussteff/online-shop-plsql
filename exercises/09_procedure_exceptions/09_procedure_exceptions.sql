-- ========================================================================
-- Exercise 9 - Stored procedure, 5 tables in one SQL statement, custom exceptions
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX9_EXCEPTII(p_email, p_nume_brand) computes how much a client spent on a
-- given manufacturer and flags operational / financial risks.
-- Handles NO_DATA_FOUND, TOO_MANY_ROWS, OTHERS and four user-defined
-- exceptions (E_BRAND_INVALID, E_FARA_ACHIZITII, E_RISC_STOC, E_SUMA_MICA).
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
