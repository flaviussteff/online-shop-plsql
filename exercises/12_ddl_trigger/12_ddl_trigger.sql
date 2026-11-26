-- ========================================================================
-- Exercise 12 - DDL trigger (schema level)
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- EX12_TRIGGER_LDD fires BEFORE CREATE / ALTER / DROP on the schema, logs
-- every operation into ISTORIC_MODIFICARI (autonomous transaction) and
-- blocks ALTER / DROP on the tables COMANDA, PRODUS, PRODUS_COMANDA and on
-- the triggers EX10_LMDCOMANDA and EX11_TRIGGER_LMD_LINIE (ORA-20045).
--
-- NOTE: once this trigger exists, the protected tables can no longer be
-- dropped. 00_cleanup drops this trigger first.
--
-- Prerequisites: run 04_create_tables and 05_insert_data first.
-- ========================================================================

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
