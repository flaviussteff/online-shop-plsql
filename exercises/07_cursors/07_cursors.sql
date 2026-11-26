-- ========================================================================
-- Exercise 7 - Stored procedure with two dependent cursors
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX7_CURSOARE(p_id_metoda_plata) walks every shipping company used with a
-- payment method (explicit cursor) and, for each company, its orders
-- (parameterized cursor that depends on the first one).
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
