create or replace package body cwms_published is

   procedure set_published_id_code (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type,
      p_object_type   in at_published_id.object_type%type,
      p_object_code   in at_published_id.object_code%type)
   is
      l_is_virtual varchar2(1) := 'F';
      l_valid_type varchar2(1) := 'F';
   begin
      delete_published_id_code(p_location_code, p_namespace, p_published_id, p_object_type);

      if p_object_code is null then
         return;
      end if;

      select 'T' 
        into l_valid_type
        from dual
       where exists (select 1 from cwms_published_type where published_object_type = p_object_type);
      
      if l_valid_type = 'F' then
         declare
            l_types varchar2(23767);
         begin
            select listagg(published_object_type, ', ')
              into l_types
              from cwms_published_type;

            cwms_err.raise(
               'ERROR',
               'Invalid object type: '
               ||p_object_type
               ||'. Must be one of: '||l_types);
         end;
      end if;

      case p_object_type
      when 'TIMESERIES' then
         insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_ts)
         values(p_location_code, p_namespace, p_published_id, p_object_type, p_object_code);

         insert into at_published_ts (location_code, namespace, published_id, ts_code)
         values(p_location_code, p_namespace, p_published_id, p_object_code);
      when 'RATING' then
         insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_rat)
         values(p_location_code, p_namespace, p_published_id, p_object_type, p_object_code);

         insert into at_published_rating (location_code, namespace, published_id, rating_spec_code)
         values(p_location_code, p_namespace, p_published_id, p_object_code);   
      when 'LOCATION_LEVEL' then
         select 'T' 
           into l_is_virtual
           from dual
          where exists (select 1 from at_virtual_location_level where location_level_code = p_object_code);
         if l_is_virtual = 'T' then
            insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_vlvl)
            values(p_location_code, p_namespace, p_published_id, p_object_type, p_object_code);
         else
            insert into at_published_id(location_code, namespace, published_id, object_type, obj_code_lvl)
            values(p_location_code, p_namespace, p_published_id, p_object_type, p_object_code);
        end if;
      else
         cwms_err.raise(
            'ERROR',
            'Unexpected object type: '||p_object_type);
      end case;
   end set_published_id_code;

   function get_published_id_code (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type,
      p_object_type   in at_published_id.object_type%type)
      return at_published_id.object_code%type
   is
      l_object_code at_published_id.object_code%type;
   begin
      select object_code
        into l_object_code
        from at_published_id
       where location_code = p_location_code
         and namespace = p_namespace
         and published_id = p_published_id
         and object_type = p_object_type;
      return l_object_code;
   exception
      when no_data_found then
         return null;
   end get_published_id_code;

   procedure delete_published_id_code (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type, 
      p_object_type   in at_published_id.object_type%type)
   is
   begin
      delete from at_published_id
            where location_code = p_location_code
              and namespace = p_namespace
              and published_id = p_published_id
              and object_type = p_object_type;
   end delete_published_id_code;

end cwms_published;
/
