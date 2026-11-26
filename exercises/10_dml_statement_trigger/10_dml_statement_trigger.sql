-- ========================================================================
-- Exercise 10 - Statement-level DML trigger
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX10_LMDCOMANDA guards the COMANDA table before UPDATE / DELETE:
--   * DELETE is refused while there are fewer than 20 orders;
--   * UPDATE prints a warning when total sales exceed 8000 RON.
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
