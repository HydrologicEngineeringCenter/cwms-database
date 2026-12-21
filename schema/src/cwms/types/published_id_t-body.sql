create or replace type body published_id_t
as 
   constructor function published_id_t(
      p_office_id    in varchar2,
      p_location_id  in varchar2,
      p_namespace    in varchar2,
      p_published_id in varchar2,
      p_object_id    in varchar2
   )
   return self as result
   is
   l_object_type cwms_published_id.id_type%type;
   begin
      self.location_code := cwms_loc.get_location_code(p_office_id, p_location_id);
      self.namespace     := upper(trim(p_namespace));
      self.published_id  := upper(trim(p_published_id));

      select id_type
        into l_object_type
        from cwms_published_id
       where published_id = self.published_id
         and namespace = self.namespace;

      case l_object_type
      when 'TIMESERIES' then
         select ts_code
           into self.object_code
           from av_cwms_ts_id
          where upper(db_office_id) = upper(trim(p_office_id))
            and upper(cwms_ts_id) = upper(trim(p_object_id));
      when 'RATING' then
         select rating_spec_code
           into self.object_code
           from av_rating_spec
          where upper(office_id) = upper(trim(p_office_id))
            and upper(rating_id) = upper(trim(p_object_id));
      when 'LOCATION_LEVEL' then
         begin
            select min(location_level_code)
              into self.object_code
              from av_location_level
             where upper(office_id) = upper(trim(p_office_id))
               and upper(location_level_id) = upper(trim(p_object_id))
               and attribute_id is null;
         exception
            when no_data_found then
               select min(location_level_code)
                 into self.object_code
                 from av_virtual_location_level
                where upper(office_id) = upper(trim(p_office_id))
                  and upper(location_level_id) = upper(trim(p_object_id))
                  and attribute_id is null;
         end;
      else cwms_err.raise('ERROR', 'Unexpected object type: '||l_object_type);
      end case;
      return;
   end; 

   member function office_id
   return varchar2
   is
      l_office_id av_loc.db_office_id%type;
   begin
      select distinct db_office_id into l_office_id from av_loc where location_code = self.location_code;
      return l_office_id;
   end;

   member function location_id
   return varchar2
   is
      l_location_id av_loc.location_id%type;
   begin
      select distinct location_id into l_location_id from av_loc where location_code = self.location_code;
      return l_location_id;
   end;

   member function public_name
   return varchar2
   is
      l_public_name cwms_published_id.public_name%type;
   begin
      select public_name
        into l_public_name
        from cwms_published_id
       where id_type = self.object_type
         and namespace = self.namespace
         and published_id = self.published_id;

      return l_public_name;
   end;

   member function base_parameter_code
   return number
   is
    l_base_parameter_code cwms_published_id.base_parameter_code%type;
   begin
      select base_parameter_code
        into l_base_parameter_code
        from cwms_published_id
       where id_type = self.object_type
         and namespace = self.namespace
         and published_id = self.published_id;

      return l_base_parameter_code;
   end;

   member function base_parameter_id
   return varchar2
   is
    l_base_parameter_id cwms_base_parameter.base_parameter_id%type;
   begin
      select base_parameter_id
        into l_base_parameter_id
        from cwms_base_parameter
       where base_parameter_code = self.base_parameter_code;

      return l_base_parameter_id;
   end;

   member function object_type
   return varchar2
   is
      l_object_type cwms_published_id.id_type%type;
   begin
      select id_type
        into l_object_type
        from cwms_published_id
       where published_id = self.published_id
         and namespace = self.namespace;

      return l_object_type;
   end;

   member function object_id
   return varchar2
   is
      l_object_id varchar2(32767);
   begin
      case self.object_type
      when 'TIMESERIES' then
         select cwms_ts_id
           into l_object_id
           from av_cwms_ts_id
          where ts_code = self.object_code;
      when 'RATING' then
         select rating_id
           into l_object_id
           from av_rating_spec
          where rating_spec_code = self.object_code
            and aliased_item is null;
      when 'LOCATION_LEVEL' then
         begin
            select distinct
                   location_level_id
              into l_object_id
              from av_location_level
             where location_level_code = self.object_code;
         exception
            when no_data_found then
               select location_level_id
                 into l_object_id
                 from av_virtual_location_level
                where location_level_code = self.object_code
                  and aliased_item is null;
         end;
      end case;
      return l_object_id;
   end;

end;
/
