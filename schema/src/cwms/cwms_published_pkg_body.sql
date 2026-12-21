create or replace package body cwms_published is

   function valid_user_for_location(
      p_locatiion_code in number)
      return boolean
   is
      l_current_user_office cwms_office.office_id%type;
      l_location_office     cwms_office.office_id%type;
   begin
      l_current_user_office := cwms_util.get_db_office_id;
      if l_current_user_office = 'CWMS' then
         return true;
      else
         select o.office_id
           into l_location_office
           from at_physical_location pl,
                at_base_location bl,
                cwms_office o
          where pl.location_code = p_locatiion_code
            and bl.base_location_code = pl.base_location_code
            and o.office_code = bl.db_office_code;

         return l_current_user_office = l_location_office;
      end if;
   end valid_user_for_location;   

   procedure set_published_id_mapping (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type,
      p_object_code   in at_published_id.object_code%type)
   is
      l_object_type  cwms_published_id.id_type%type;
      l_namespace    cwms_published_id.namespace%type    :=  upper(trim(p_namespace));
      l_published_id cwms_published_id.published_id%type :=  upper(trim(p_published_id));
      l_is_virtual   varchar2(1) := 'F';
   begin
      if not valid_user_for_location(p_location_code) then
         cwms_err.raise('ERROR', 'Cannot set mapping for a location belonging to another office.');
      end if;

      delete_published_id_mapping(p_location_code, l_namespace, l_published_id);

      if p_object_code is null then
         return;
      end if;

      select id_type
        into l_object_type
        from cwms_published_id
       where published_id = l_published_id
         and namespace = l_namespace;

      case l_object_type
      when 'TIMESERIES' then
         insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_ts)
         values(p_location_code, l_namespace, l_published_id, l_object_type, p_object_code);
      when 'RATING' then
         insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_rat)
         values(p_location_code, l_namespace, l_published_id, l_object_type, p_object_code);
      when 'LOCATION_LEVEL' then
         select case
                when exists (select 1 from av_virtual_location_level where location_level_code = p_object_code) then 'T'
                else 'F'
                end
         into l_is_virtual
         from dual;
         if l_is_virtual = 'T' then
            insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_vlvl)
            values(p_location_code, l_namespace, l_published_id, l_object_type, p_object_code);
         else
            insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_lvl)
            values(p_location_code, l_namespace, l_published_id, l_object_type, p_object_code);
        end if;
      else
         cwms_err.raise(
            'ERROR',
            'Unexpected object type: '||l_object_type);
      end case;
   end set_published_id_mapping;

   procedure set_published_id_mapping(
      p_published_id in published_id_t
   )
   is
   begin
      set_published_id_mapping(
         p_published_id.location_code,
         p_published_id.namespace,
         p_published_id.published_id,
         p_published_id.object_code);
   end;

   procedure set_published_id_mappings(
      p_published_ids in published_id_tab_t
   )
   is
   begin
      for i in 1..p_published_ids.count loop
         set_published_id_mapping(p_published_ids(i));
      end loop;
   end set_published_id_mappings;

   function get_published_id_mapping (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type)
      return at_published_id.object_code%type
   is
      l_object_type  cwms_published_id.id_type%type;
      l_namespace    cwms_published_id.namespace%type    :=  upper(trim(p_namespace));
      l_published_id cwms_published_id.published_id%type :=  upper(trim(p_published_id));
      l_object_code at_published_id.object_code%type;
   begin
      select id_type
        into l_object_type
        from cwms_published_id
       where published_id = l_published_id
         and namespace = l_namespace;

      select object_code
        into l_object_code
        from at_published_id
       where location_code = p_location_code
         and namespace = l_namespace
         and published_id = l_published_id
         and object_type = l_object_type;

      return l_object_code;
   exception
      when no_data_found then
         return null;
   end get_published_id_mapping;

   function get_published_id_mappings(
      p_office_ids    in varchar2 default null,
      p_location_ids  in varchar2 default '*',
      p_namespaces    in varchar2 default '*',
      p_published_ids in varchar2 default '*')
      return published_id_tab_t
   is
      l_mappings published_id_tab_t := published_id_tab_t();
      l_office_ids cwms_office.office_id%type := nvl(p_office_ids, cwms_util.get_db_office_id);
   begin
      for rec in (select location_code,
                         namespace,
                         published_id,
                         object_code
                    from av_published_id
                   where office_id like cwms_util.normalize_wildcards(upper(trim(l_office_ids)))      
                     and upper(location_id) like cwms_util.normalize_wildcards(upper(trim(p_location_ids)))
                     and upper(namespace) like cwms_util.normalize_wildcards(upper(trim(p_namespaces)))
                     and upper(published_id) like cwms_util.normalize_wildcards(upper(trim(p_published_ids)))
                 )
      loop
         l_mappings.extend;
         dbms_output.put_line('==> '||l_mappings.count||' '||rec.published_id);
         l_mappings(l_mappings.count) := published_id_t(
            rec.location_code,
            rec.namespace,
            rec.published_id,
            rec.object_code);
      end loop;
      return l_mappings;
   end get_published_id_mappings;

   procedure delete_published_id_mapping (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type)
   is
      l_object_type  cwms_published_id.id_type%type;
      l_namespace    cwms_published_id.namespace%type    :=  upper(trim(p_namespace));
      l_published_id cwms_published_id.published_id%type :=  upper(trim(p_published_id));
   begin
      if not valid_user_for_location(p_location_code) then
         cwms_err.raise('ERROR', 'Cannot delete mapping for a location belonging to another office.');
      end if;

      select id_type
        into l_object_type
        from cwms_published_id
       where published_id = l_published_id
         and namespace = l_namespace;

      delete from at_published_id
            where location_code = p_location_code
              and namespace = l_namespace
              and published_id = l_published_id
              and object_type = l_object_type;
   end delete_published_id_mapping;

   procedure delete_published_id_mapping(
      p_published_id in published_id_t
   )
   is
   begin
      delete_published_id_mapping(
         p_published_id.location_code,
         p_published_id.namespace,
         p_published_id.published_id);
   end delete_published_id_mapping;

   procedure delete_published_id_mappings(
      p_published_ids in published_id_tab_t
   )
   is
   begin
      for i in 1..p_published_ids.count loop
         delete_published_id_mapping(p_published_ids(i));
      end loop;
   end delete_published_id_mappings;

end cwms_published;
/
