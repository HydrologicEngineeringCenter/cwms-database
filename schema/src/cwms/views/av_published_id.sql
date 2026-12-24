/*
 * Copyright (c) 2026
 * United States Army Corps of Engineers - Hydrologic Engineering Center (USACE/HEC)
 * All Rights Reserved.  USACE PROPRIETARY/CONFIDENTIAL.
 * Source may not be released without written approval from HEC
 */
delete from at_clob where id = '/VIEWDOCS/AV_PUBLISHED_ID';
insert into at_clob values (cwms_seq.nextval, 53, '/VIEWDOCS/AV_PUBLISHED_ID', null,
'
/**
 * Displays information about published objects
 *
 * @field location_code       The numeric key of the location for the published object
 * @field namespace           The namespace the object is published to
 * @field published_id        The name the object is published as
 * @field object_type         The type of object being published
 * @field object_code         The type-dependent numeric key of the published object
 * @field base_parameter_code The numeric key of the base parameter of the published object
 * @field office_id           The name of the office that owns the location for the published object
 * @field location_id         The name of the location for the published object
 * @field public_name         The public name associated with published_id
 * @field base_parameter_id   The name of the base parameter of the published object
 * @field object_id           The type-dependent name of the published object
 *
 *    When inserting into AV_PUBLISHED_ID, only four pieces of information are allowed, and all four are required:
 *
 *       1. Location:     location code xor office ID and location ID
 *       2. Namespace:    e.g., ''PUBLISHED'', ''REGI''
 *       3. Published ID: e.g., ''TS_ELEV'', ''RATING_ELEV_STOR'', ''LEVEL_ELEV_TOP_OF_NORMAL''
 *       4. Object:       code xor ID for time series, rating, or location level
 *
 *       Over-specifying the location or object (by specifying codes *and* IDs) raises an exception
 *
 *    When updating AV_PUBLISHED_ID, only the object (code xor ID) is allowed / required
 *
 *    NOTE: As in any raw SQL, if you underspecify the rows to update or delete, all rows matching the WHERE
 *         clause will be affected. There are no guardrails for updates or deletes except the following:
 *
 *       1. Trying to modify rows for other offices raises an exception (applies also to inserts)
 *          CAVEAT: If the user''s current office is set to ''CWMS'', rows for any office may be modified.
 *
 *       2. Objects are type-specific (e.g., specifying a rating object for a published ID that is not a
 *          RATING type raises an exception)
 *
 *       3. Objects are base_parameter-specific (e.g., specifying a Stage time series for published ID that
 *          has a base parameter of ''Elev'' raises an exception)
 *
 *    It is possible to delete all rows for the user''s office in a single statement, whether intended or not.
 *
 *    It is also possible to update all elevation time series rows for all namespaces for the user''s office 
 *    to a single time series in one statement, whether intended or not.
 *
 */
');
create or replace force view av_published_id (
   location_code,
   namespace,
   published_id,
   object_type,
   object_code,
   base_parameter_code,
   office_id,
   location_id,
   public_name,
   base_parameter_id,
   object_id
)
as 
------------------------------------------------------------------------------------------
-- Use the following WITH clause instead of AV_LOCATION_LEVEL because AV_LOCATION_LEVEL --
-- selects from DUAL, which cannot be combined with granting INSERT, UPDATE, and DELETE --
-- on this view, which is required to implement the INSETEAD OF... triggers below.      --
------------------------------------------------------------------------------------------
with 
   location_levels as (
      select ll.location_code,
            ll.location_level_code,
            o.office_id,
            bl.base_location_id||substr('-', 1, length(pl.sub_location_id))||pl.sub_location_id as location_id,
            bl.base_location_id||substr('-', 1, length(pl.sub_location_id))||pl.sub_location_id
            ||'.'||bp.base_parameter_id||substr('-', 1, length(p.sub_parameter_id))||p.sub_parameter_id
            ||'.'||pt.parameter_type_id
            ||'.'||d.duration_id
            ||'.'||sp.specified_level_id as location_level_id
      from at_location_level ll,
            at_physical_location pl,
            at_base_location bl,
            cwms_office o,
            at_parameter p,
            cwms_base_parameter bp,
            cwms_parameter_type pt,
            cwms_duration d,
            at_specified_level sp
      where pl.location_code = ll.location_code
         and bl.base_location_code = pl.base_location_code
         and o.office_code = bl.db_office_code
         and p.parameter_code = ll.parameter_code
         and bp.base_parameter_code = p.base_parameter_code
         and pt.parameter_type_code = ll.parameter_type_code
         and d.duration_code = ll.duration_code
         and sp.specified_level_code = ll.specified_level_code
   )
select q1.location_code,
       q1.namespace,
       q1.published_id,
       q1.object_type,
       q1.object_code,
       q1.base_parameter_code,
       q1.office_id,
       q1.location_id,
       q1.public_name,
       q1.base_parameter_id,
       case q1.object_type
       when 'TIMESERIES' then q2.cwms_ts_id
       when 'RATING' then q3.rating_id
       when 'LOCATION_LEVEL' then nvl(q4.location_level_id, q5.location_level_id)
       end as object_id
  from (select p.location_code,
               p.namespace,
               p.published_id,
               p.object_type,
               p.object_code,
               p2.base_parameter_code,
               o.office_id,
               bl.base_location_id||substr('-', 1, length(pl.sub_location_id))||pl.sub_location_id as location_id,
               p2.public_name,
               bp.base_parameter_id
          from at_published_id p,
               cwms_published_id p2,
               cwms_base_parameter bp,
               at_physical_location pl,
               at_base_location bl,
               cwms_office o
         where pl.location_code = p.location_code
           and p2.published_id = p.published_id
           and bp.base_parameter_code = p2.base_parameter_code
           and bl.base_location_code = pl.base_location_code
           and o.office_code = bl.db_office_code
       ) q1
       left outer join
       (select ts_code,
               cwms_ts_id
          from av_cwms_ts_id
       ) q2 on q2.ts_code = q1.object_code
       left outer join
       (select rating_spec_code,
               rating_id
          from av_rating_spec
         where aliased_item is null 
       ) q3 on q3.rating_spec_code = q1.object_code
       left outer join
       (select location_level_code,
               location_level_id
          from av_virtual_location_level
         where aliased_item is null
       ) q4 on q4.location_level_code = q1.object_code
       left outer join
       (select location_level_code,
               location_level_id
          from location_levels
       ) q5 on q5.location_level_code = q1.object_code;

create or replace trigger av_published_id_insert
   instead of insert
   on av_published_id
   for each row
declare
   l_location_code av_published_id.location_code%type;
   l_object_code   av_published_id.object_code%type;
   l_object_type   av_published_id.object_type%type;
   c_allowable     constant varchar2(32767) := chr(10)||
                      'Allowable/Required values for insert into CWMS_V_PUBLISHED_ID are:'
                      ||chr(10)||'   location_code or office_id/location_id,'
                      ||chr(10)||'   namespace,'
                      ||chr(10)||'   published_id,'
                      ||chr(10)||'   object_code or object_id';
begin
   --------------------------------
   -- handle unsupported updates --
   --------------------------------
   if :new.object_type is not null then
      raise_application_error(
         -20998,
         'ERROR: Object type specified on insert'||c_allowable);
   end if;
   if :new.base_parameter_code is not null or :new.base_parameter_id is not null then
      raise_application_error(
         -20998,
         'ERROR: Base parameter code or ID specified on insert'||c_allowable);
   end if;
   if :new.public_name is not null then
      raise_application_error(
         -20998,
         'ERROR: Public name specified on insert'||c_allowable);
   end if;
   ----------------------------
   -- handle text parameters --
   ----------------------------
   if :new.namespace is null then
      raise_application_error(
         -20998,
         'ERROR: Namespace not specified on insert.'||c_allowable);
   end if;
   if :new.published_id is null then
      raise_application_error(
         -20998,
         'ERROR: Published ID not specified on insert.'||c_allowable);
   end if;
   --------------------------
   -- handle location code --
   --------------------------
   if :new.location_code is null then
      if :new.office_id is null or :new.location_id is null then
         raise_application_error(
            -20998,
            'ERROR: Location not specified on insert.'||c_allowable);
      end if;
      begin
         select distinct
                location_code
           into l_location_code
           from av_loc
          where db_office_id = upper(trim(:new.office_id))
            and upper(location_id) = upper(trim(:new.location_id));
      exception
         when no_data_found then
            raise_application_error(
               -20998,
               'ERROR: No such location: '||:new.office_id||'/'||:new.location_id);
      end;
   else
      if :new.office_id is not null or :new.location_id is not null then
         raise_application_error(
            -20998,
            'ERROR: Location over-specified on insert.'||c_allowable);
      end if;
      l_location_code := :new.location_code;
   end if;
   ------------------------
   -- handle object code --
   ------------------------
   if :new.object_code is null then
      if :new.object_id is null then
         raise_application_error(
            -20998,
            'ERROR: Published object not specified on insert.'||c_allowable);
      end if;
      begin
         select id_type
           into l_object_type
           from cwms_published_id
          where published_id = upper(trim(:new.published_id))
            and namespace = upper(trim(:new.namespace));
      exception
         when no_data_found then
            raise_application_error(
               -20998,
               'ERROR: No published ID type found for '||:new.namespace||'/'||:new.published_id);
      end;

      case l_object_type
      when 'TIMESERIES' then
         begin
            select ts_code
              into l_object_code
              from at_cwms_ts_id
             where location_code = l_location_code
               and upper(cwms_ts_id) = upper(trim(:new.object_id));
         exception
            when no_data_found then
            raise_application_error(
               -20998,
               'ERROR: No such time series: '||:new.object_id);
         end;
      when 'RATING' then
         begin
            select v.rating_spec_code
              into l_object_code
              from at_rating_spec t,
                   at_physical_location pl,
                   at_base_location bl,
                   cwms_office o,
                   av_rating_spec v
             where t.location_code = l_location_code
               and pl.location_code = t.location_code
               and bl.base_location_code = pl.base_location_code
               and o.office_code = bl.db_office_code
               and v.office_id = o.office_id
               and v.location_id = bl.base_location_id||substr('-', 1, length(pl.sub_location_id))||pl.sub_location_id
               and upper(v.rating_id) = upper(trim(:new.object_id))
               and v.aliased_item is null;
         exception
            when others then
               raise_application_error(
                  -20998,
                  'ERROR: No such rating spec: '||:new.object_id);
         end;
      when 'LOCATION_LEVEL' then
         begin
            select min(location_level_code)
              into l_object_code
              from av_virtual_location_level
             where upper(location_level_id) = upper(trim(:new.object_id))
               and attribute_id is null
               and aliased_item is null;
            if l_object_code is null then
               raise no_data_found;
            end if;
         exception
            when no_data_found then
               begin
                  select min(location_level_code)
                    into l_object_code
                    from av_location_level
                   where upper(location_level_id) = upper(trim(:new.object_id))
                     and attribute_id is null;
               exception
                  when others then
                     raise_application_error(
                        -20998,
                        'ERROR: No such location_level: '||:new.object_id);
               end;
         end;
      else
         raise_application_error(
            -20998,
            'ERROR: Unexpected object type: '||l_object_type);
      end case;
   else
      if :new.object_id is not null then
         raise_application_error(
            -20998,
            'ERROR: Published object over-specified on insert.'||c_allowable);
      end if;
      l_object_code := :new.object_code;
   end if;
   ---------------------
   -- call the PL/SQL --
   ---------------------
   cwms_published.set_published_id_mapping (
      p_location_code => l_location_code,
      p_namespace     => upper(trim(:new.namespace)),
      p_published_id  => upper(trim(:new.published_id)),
      p_object_code   => l_object_code);
end;
/

create or replace trigger av_published_id_update
   instead of update
   on av_published_id
   for each row
declare
   l_object_code                   av_published_id.object_code%type;
   l_location_code_specified       boolean := case when :new.location_code = :old.location_code then false else true end;
   l_office_id_specified           boolean := case when :new.office_id = :old.office_id then false else true end;
   l_location_id_specified         boolean := case when :new.location_id = :old.location_id then false else true end;
   l_namespace_specified           boolean := case when :new.namespace = :old.namespace then false else true end;
   l_published_id_specified        boolean := case when :new.published_id = :old.published_id then false else true end;
   l_object_type_specified         boolean := case when :new.object_type = :old.object_type then false else true end;
   l_base_parameter_code_specified boolean := case when :new.base_parameter_code = :old.base_parameter_code then false else true end;
   l_base_parameter_id_specified   boolean := case when :new.base_parameter_id = :old.base_parameter_id then false else true end;
   l_public_name_specified         boolean := case when :new.public_name = :old.public_name then false else true end;
   l_object_code_specified         boolean := case when :new.object_code = :old.object_code then false else true end;
   l_object_id_specified           boolean := case when :new.object_id = :old.object_id then false else true end;
begin
   --------------------------------
   -- handle unsupported updates --
   --------------------------------
   if l_location_code_specified       
      or l_office_id_specified           
      or l_location_id_specified         
      or l_namespace_specified           
      or l_published_id_specified        
      or l_object_type_specified         
      or l_base_parameter_code_specified 
      or l_base_parameter_id_specified   
      or l_public_name_specified         
   then
      raise_application_error(
         -20998,
         'ERROR: Only object_code or object_id is allowed to be updated on CWMS_V_PUBLISHED_ID');
   end if;
   ------------------------
   -- handle object code --
   ------------------------
   if not l_object_code_specified then
      if not l_object_id_specified then
         raise_application_error(
            -20998,
            'ERROR: Published object either not specified or unchanged on update of CWMS_V_PUBLISHED_ID.');
      end if;
      case :old.object_type
      when 'TIMESERIES' then
         select ts_code
           into l_object_code
           from at_cwms_ts_id
          where location_code = :old.location_code
            and upper(cwms_ts_id) = upper(trim(:new.object_id));
      when 'RATING' then
         select v.rating_spec_code
           into l_object_code
           from at_rating_spec t,
                av_rating_spec v
          where t.location_code = location_code
            and upper(v.rating_id) = upper(trim(:new.object_id))
            and v.aliased_item is null;
      when 'LOCATION_LEVEL' then
         begin
            select min(location_level_code)
              into l_object_code
              from av_virtual_location_level
             where upper(location_level_id) = upper(trim(:new.object_id))
               and attribute_id is null
               and aliased_item is null;
            if l_object_code is null then
               raise no_data_found;
            end if;
         exception
            when no_data_found then
               select min(location_level_code)
                 into l_object_code
                 from av_location_level
                where upper(location_level_id) = upper(trim(:new.object_id))
                  and attribute_id is null;
               if l_object_code is null then
                  raise no_data_found;
               end if;
         end;
      else
         raise_application_error(
            -20998,
            'ERROR: Unexpected object type: '||:old.object_type);
      end case;
   else
      if l_object_id_specified then
         raise_application_error(
            -20998,
            'ERROR: Published object over-specified on update of CWMS_V_PUBLISHED_ID.');
      end if;
      l_object_code := :new.object_code;
   end if;
   ---------------------
   -- call the PL/SQL --
   ---------------------
   cwms_published.set_published_id_mapping (
      p_location_code => :old.location_code,
      p_namespace     => :old.namespace,
      p_published_id  => :old.published_id,
      p_object_code   => l_object_code);
end;
/

create or replace trigger av_published_id_delete
   instead of delete
   on av_published_id
   for each row
begin
   ---------------------
   -- call the PL/SQL --
   ---------------------
   cwms_published.delete_published_id_mapping (
      p_location_code => :old.location_code,
      p_namespace     => :old.namespace,
      p_published_id  => :old.published_id);
end;
/


grant select, insert, update, delete on av_published_id to m5hectest;
create or replace public synonym cwms_v_published_id for av_published_id;
