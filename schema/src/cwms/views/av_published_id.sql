/*
 * Copyright (c) 2026
 * United States Army Corps of Engineers - Hydrologic Engineering Center (USACE/HEC)
 * All Rights Reserved.  USACE PROPRIETARY/CONFIDENTIAL.
 * Source may not be released without written approval from HEC
 */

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
select p.location_code,
       p.namespace,
       p.published_id,
       p.object_type,
       p.object_code,
       p2.base_parameter_code,
       o.office_id,
       bl.base_location_id||substr('-', 1, length(pl.sub_location_id))||pl.sub_location_id as location_id,
       p2.public_name,
       bp.base_parameter_id,
       case p.object_type
       when 'TIMESERIES' then ts.cwms_ts_id
       when 'RATING' then rs.rating_id
       when 'LOCATION_LEVEL' then nvl(vll.location_level_id, ll.location_level_id)
       end as object_id
  from at_published_id p,
       cwms_published_id p2,
       cwms_base_parameter bp,
       at_physical_location pl,
       at_base_location bl,
       cwms_office o,
       av_cwms_ts_id ts,
       av_rating_spec rs,
       av_location_level ll,
       av_virtual_location_level vll
 where pl.location_code = p.location_code
   and p2.published_id = p.published_id
   and bp.base_parameter_code = p2.base_parameter_code
   and bl.base_location_code = pl.base_location_code
   and o.office_code = bl.db_office_code
   and ts.ts_code (+) = p.object_code
   and (rs.rating_spec_code (+) = p.object_code and rs.aliased_item is null)
   and ll.location_level_code (+) = p.object_code
   and (vll.location_level_code (+) = p.object_code and vll.aliased_item is null);

grant select on av_published_id to cwms_user;
create or replace public synonym cwms_v_published_id for av_published_id;


