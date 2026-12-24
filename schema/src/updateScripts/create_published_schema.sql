define cwms_schema = CWMS_20
define cwms_dba_schema = CWMS_DBA
@../cwms/tables/cwms_published_type
@../cwms/tables/cwms_published_id
@../cwms/tables/at_a2w_attributes
create or replace TRIGGER ST_A2W_ATTRIBUTES BEFORE DELETE OR INSERT OR UPDATE
              ON AT_A2W_ATTRIBUTES REFERENCING NEW AS NEW OLD AS OLD

             DECLARE

             l_priv   VARCHAR2 (16);
             BEGIN
             l_priv := NVL(SYS_CONTEXT ('CWMS_ENV', 'CWMS_PRIVILEGE'),''); 
             IF (l_priv <> 'CAN_WRITE' AND user NOT IN ('SYS', 'CWMS_20', upper('builduser')))
             THEN

               CWMS_20.CWMS_ERR.RAISE('NO_WRITE_PRIVILEGE');

             END IF;
           END;
/
@../cwms/tables/at_published_id
create or replace TRIGGER ST_PUBLISHED_ID BEFORE DELETE OR INSERT OR UPDATE
              ON AT_PUBLISHED_ID REFERENCING NEW AS NEW OLD AS OLD

             DECLARE

             l_priv   VARCHAR2 (16);
             BEGIN
             l_priv := NVL(SYS_CONTEXT ('CWMS_ENV', 'CWMS_PRIVILEGE'),''); 
             IF (l_priv <> 'CAN_WRITE' AND user NOT IN ('SYS', 'CWMS_20', upper('builduser')))
             THEN

               CWMS_20.CWMS_ERR.RAISE('NO_WRITE_PRIVILEGE');

             END IF;
           END;
/
@../cwms/views/av_a2w_attributes
@../cwms/views/av_published_id
@../cwms/types/published_id_t
@../cwms/types/published_id_t-body
@../cwms/types/published_id_tab_t
@../cwms/cwms_published_pkg
@../cwms/cwms_published_pkg_body
@../cwms/cwms_a2w_pkg
@../cwms/cwms_a2w_pkg_body
@../cwms/cwms_loc_pkg_body
@../cwms/cwms_rating_pkg_body
@../cwms/cwms_ts_pkg_body
@../cwms/cwms_level_pkg_body
@./util/compile_objects
exit