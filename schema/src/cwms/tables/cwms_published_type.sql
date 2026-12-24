/*
 * Copyright (c) 2026
 * United States Army Corps of Engineers - Hydrologic Engineering Center (USACE/HEC)
 * All Rights Reserved.  USACE PROPRIETARY/CONFIDENTIAL.
 * Source may not be released without written approval from HEC
 */

create table cwms_published_type (
    published_object_type varchar2(32),
    published_id_prefix   varchar2(15) not null,
    constraint cwms_published_type_pk primary key (published_object_type) using index,
    constraint cwms_published_type_ck1 check (published_object_type = upper(trim(published_object_type))),
    constraint cwms_published_type_ck2 check (published_id_prefix = upper(rtrim(trim(published_id_prefix), '_')))
) tablespace cwms_20at_data;

comment on table  cwms_published_type is 'Holds possible object types and ID prefixes for publishing';
comment on column cwms_published_type.published_object_type is 'Object type for publishing';
comment on column cwms_published_type.published_id_prefix is 'Prefix to be combined with parameter to make published ID (without trailing underscore)';

create unique index cwms_published_type_prefix on cwms_published_type (published_id_prefix) tablespace cwms_20at_data;

insert into cwms_published_type values ('TIMESERIES',     'TS');
insert into cwms_published_type values ('RATING',         'RATING');
insert into cwms_published_type values ('LOCATION_LEVEL', 'LEVEL');

commit;
