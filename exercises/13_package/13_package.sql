-- ========================================================================
-- Exercise 13 - Package: order processing and customer loyalty
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX13_PACKAGE contains:
--   * types     : t_produs_item (RECORD), t_colectie_produse (nested table)
--   * functions : fn_verificare_stoc, fn_validare_comanda,
--                 fn_calcul_valoare_comanda, fn_calcul_puncte_loialitate
--   * procedures: pr_inregistrare_procesare_comanda,
--                 pr_recalculare_valoare_comanda, pr_afisare_status_clienti
-- Loyalty points = FLOOR(value of delivered orders / 10);
-- rank: GOLD >= 100 points, SILVER >= 50 points, otherwise BRONZE.
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
