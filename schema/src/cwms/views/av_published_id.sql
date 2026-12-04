/*
 * Copyright (c) 2026
 * United States Army Corps of Engineers - Hydrologic Engineering Center (USACE/HEC)
 * All Rights Reserved.  USACE PROPRIETARY/CONFIDENTIAL.
 * Source may not be released without written approval from HEC
 */

create or replace force view av_published_id (
   location_code,
   namespace,
   published_id,
   object_type,
   object_code
)
as 
select location_code,
       namespace,
       published_id,
       object_type,
       object_code
  from at_published_id;

grant select on av_published_id to cwms_user;
create or replace public synonym cwms_v_published_id for av_published_id;


