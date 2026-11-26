-- ========================================================================
-- Run every exercise script in order
-- Online Shop - Oracle PL/SQL project (Oracle Database 19c)
-- ------------------------------------------------------------------------
-- Usage (SQL*Plus, SQLcl or SQL Developer "Run Script" / F5),
-- from inside the exercises/ folder:   @run_all.sql
--
-- Tip: run 00_cleanup/00_cleanup.sql first to start from an empty schema.
-- ========================================================================

SET SERVEROUTPUT ON;

@@04_create_tables/04_create_tables.sql
@@05_insert_data/05_insert_data.sql
@@06_collections/06_collections.sql
@@07_cursors/07_cursors.sql
@@08_function_exceptions/08_function_exceptions.sql
@@09_procedure_exceptions/09_procedure_exceptions.sql
@@10_dml_statement_trigger/10_dml_statement_trigger.sql
@@11_dml_row_trigger/11_dml_row_trigger.sql
@@12_ddl_trigger/12_ddl_trigger.sql
@@13_package/13_package.sql
