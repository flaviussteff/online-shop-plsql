-- ========================================================================
-- Exercise 6 - Stored procedure using all 3 collection types
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX6_COLECTII(p_id_categorie) builds a revenue report for a product
-- category, counting only "priority" orders (status plasata / procesata).
-- Uses a VARRAY, a nested table and an associative array.
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
