-- ========================================================================
-- Helper - Drop every object created by the project
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- Run this to reset the schema before re-running the scripts.
-- Objects that do not exist are silently skipped.
-- ========================================================================

BEGIN
    -- the DDL trigger must go first, otherwise it blocks the DROP statements
    FOR o IN (
        SELECT 'TRIGGER EX12_TRIGGER_LDD' AS obj FROM dual UNION ALL
        SELECT 'PACKAGE EX13_PACKAGE' FROM dual UNION ALL
        SELECT 'PROCEDURE EX6_COLECTII' FROM dual UNION ALL
        SELECT 'PROCEDURE EX7_CURSOARE' FROM dual UNION ALL
        SELECT 'FUNCTION EX8_EXCEPTII' FROM dual UNION ALL
        SELECT 'PROCEDURE EX9_EXCEPTII' FROM dual UNION ALL
        SELECT 'TABLE TABEL_TEST CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE ISTORIC_MODIFICARI CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE PRODUS_COMANDA CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE COMANDA CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE ADRESA_LIVRARE CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE MOD_PLATA CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE TRANSPORT CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE ADRESA CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE CONTACT CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE CLIENT CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE IMAGINE_PRODUS CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE PRODUS CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE CATEGORIE CASCADE CONSTRAINTS' FROM dual UNION ALL
        SELECT 'TABLE PRODUCATOR CASCADE CONSTRAINTS' FROM dual
    ) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP ' || o.obj;
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
    END LOOP;
END;
/
