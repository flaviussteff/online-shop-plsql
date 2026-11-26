-- ========================================================================
-- Exercise 11 - Row-level DML trigger
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX11_TRIGGER_LMD_LINIE runs before INSERT / UPDATE on PRODUS_COMANDA:
--   * rejects sale prices below 90% of the list price (ORA-20020);
--   * rejects quantities larger than the available stock (ORA-20021);
--   * updates PRODUS.stoc using the quantity difference;
--   * warns when the remaining stock drops below 5 units.
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
