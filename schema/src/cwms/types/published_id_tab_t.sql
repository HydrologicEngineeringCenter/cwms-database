create or replace type published_id_tab_t as table of published_id_t;
/
create or replace public synonym cwms_t_published_tab for published_id_tab_t;
/
