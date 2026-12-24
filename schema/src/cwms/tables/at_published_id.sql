create table at_published_id(
   location_code number(14)   not null,
   namespace     varchar2(32) not null,
   published_id  varchar(24)  not null,
   object_type   varchar2(14) not null,
   obj_code_ts   number(14),
   obj_code_rat  number(14),
   obj_code_lvl  number(14),
   obj_code_vlvl number(14),
   object_code   number(14)  generated always as (coalesce(obj_code_ts, obj_code_rat, obj_code_lvl, obj_code_vlvl)) virtual not null,
   constraint at_published_id_pk      primary key (location_code, namespace, published_id, object_type),
   constraint at_published_id_fk_loc  foreign key (location_code) references at_physical_location (location_code),
   constraint at_published_id_fk_pub  foreign key (namespace, published_id) references cwms_published_id (namespace, published_id),
   constraint at_published_id_fk_type foreign key (object_type)   references cwms_published_type (published_object_type),
   constraint at_published_id_fk_ts   foreign key (obj_code_ts)   references at_cwms_ts_spec (ts_code),
   constraint at_published_id_fk_rat  foreign key (obj_code_rat)  references at_rating_spec (rating_spec_code),
   constraint at_published_id_fk_lvl  foreign key (obj_code_lvl)  references at_location_level (location_level_code),
   constraint at_published_id_fk_vlvl foreign key (obj_code_vlvl) references at_virtual_location_level (location_level_code),
   constraint at_published_id_ck_code check ((obj_code_ts   is not null and coalesce(obj_code_rat, obj_code_lvl, obj_code_vlvl) is null) or
                                             (obj_code_rat  is not null and coalesce(obj_code_ts,  obj_code_lvl, obj_code_vlvl) is null) or
                                             (obj_code_lvl  is not null and coalesce(obj_code_ts,  obj_code_rat, obj_code_vlvl) is null) or
                                             (obj_code_vlvl is not null and coalesce(obj_code_ts,  obj_code_rat, obj_code_lvl ) is null))
) tablespace cwms_20at_data;

comment on table  at_published_id is 'Maps locations and published identifiers to the corresponding published data';
comment on column at_published_id.location_code is 'Foreign key to AT_PHYSICAL_LOCATION';
comment on column at_published_id.namespace     is 'Foreign key to CWMS_PUBLISHED_ID';
comment on column at_published_id.published_id  is 'Foreign key to CWMS_PUBLISHED_ID';
comment on column at_published_id.object_type   is 'Type of object being mapped (constrained via CWMS_PUBLISHED_TYPE table)';
comment on column at_published_id.obj_code_ts   is 'Foreign key to AT_CWMS_TS_SPEC';
comment on column at_published_id.obj_code_rat  is 'Foreign key to AT_CWMS_RATING_SPEC';
comment on column at_published_id.obj_code_lvl  is 'Foreign key to AT_LOCATION_LEVEL';
comment on column at_published_id.obj_code_vlvl is 'Foreign key to AT_VIRTUAL_LOCATION_LEVEL';
comment on column at_published_id.object_code   is 'Numeric database ocode of the mapped objects';

create or replace trigger at_published_id_t01
   before insert or update of namespace, published_id, obj_code_ts, obj_code_rat, obj_code_lvl, obj_code_vlvl
   on at_published_id
   for each row
declare
   l_pub_base_parameter_code number(14);
   l_obj_base_parameter_code number(14);
begin
   begin
      select base_parameter_code
        into l_pub_base_parameter_code
        from cwms_published_id
       where id_type = :new.object_type
         and namespace = :new.namespace
         and published_id = :new.published_id;
   exception
      when no_data_found then
         cwms_err.raise(
            'ITEM_DOES_NOT_EXIST',
            'CWMS_PUBLISHED_ID '
            ||:new.object_type||'/'||:new.namespace||'.'||:new.published_id);
   end;
   case :new.object_type
   when 'TIMESERIES' then
      begin
         select p.base_parameter_code
           into l_obj_base_parameter_code
           from at_parameter p,
                at_cwms_ts_spec ts
         where ts.ts_code = :new.obj_code_ts
           and p.parameter_code = ts.parameter_code;
      exception
         when no_data_found then
            cwms_err.raise(
               'ITEM_DOES_NOT_EXIST',
               'Timeseries with code='||:new.obj_code_ts);
      end;
   when 'RATING' then
      begin
         select p.base_parameter_code
           into l_obj_base_parameter_code
           from at_parameter p,
                at_rating_template rt,
                at_rating_spec rs
         where rs.rating_spec_code = :new.obj_code_rat
           and rt.template_code = rs.template_code
           and p.parameter_code = rt.dep_parameter_code;
      exception
         when no_data_found then
            cwms_err.raise(
               'ITEM_DOES_NOT_EXIST',
               'Rating Spec with code='||:new.obj_code_rat);
      end;
   when 'LOCATION_LEVEL' then
      if :new.obj_code_lvl is not null then
         begin
            select p.base_parameter_code
              into l_obj_base_parameter_code
              from at_parameter p,
                   at_location_level ll
             where ll.location_level_code = :new.obj_code_lvl
               and p.parameter_code = ll.parameter_code;
         exception
            when no_data_found then
               cwms_err.raise(
                  'ITEM_DOES_NOT_EXIST',
                  'Location level with code='||:new.obj_code_lvl);
         end;
      else
         begin
            select p.base_parameter_code
              into l_obj_base_parameter_code
              from at_parameter p,
                   at_virtual_location_level vll
             where vll.location_level_code = :new.obj_code_vlvl
               and p.parameter_code = vll.parameter_code;
         exception
            when no_data_found then
               cwms_err.raise(
                  'ITEM_DOES_NOT_EXIST',
                  'Virtual ocation level with code='||:new.obj_code_lvl);
         end;
      end if;
      else
         cwms_err.raise('ERROR', 'Unexpected object type: '||:new.object_type);
   end case;
   
   if l_obj_base_parameter_code != l_pub_base_parameter_code then
      cwms_err.raise(
         'ERROR',
         'Base parameter code ('
         ||l_obj_base_parameter_code||') of specified object (code='
         ||coalesce(:new.obj_code_ts, :new.obj_code_rat, :new.obj_code_lvl, :new.obj_code_vlvl)
         ||') does not equal published base parameter code ('
         ||l_pub_base_parameter_code||')');
   end if;

end at_published_id_t01;
/
