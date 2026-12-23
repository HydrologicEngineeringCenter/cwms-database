/*
 * Copyright (c) 2026
 * United States Army Corps of Engineers - Hydrologic Engineering Center (USACE/HEC)
 * All Rights Reserved.  USACE PROPRIETARY/CONFIDENTIAL.
 * Source may not be released without written approval from HEC
 */

--------------------------------------------------------------------------------
-- Tests CWMS_A2W, which holds the A2W procedures that CWMS_CMA delegates to:
-- p_load_a2w_by_location, p_clear_a2w_ts_code, p_set_a2w_num_tsids and
-- p_add_missing_a2w_rows. Unlike CWMS_CMA, CWMS_A2W is installed by the schema
-- build, so these tests run in CI.
--------------------------------------------------------------------------------
create or replace package test_cwms_a2w as
   --%suite(Test schema for cwms_a2w)
   --%rollback(manual)
   --%afterall(teardown)
   --%beforeall(setup)

   procedure setup;

   --%test(Test that p_load_a2w_by_location creates AT_A2W_ATTRIBUTES/AT_PUBLISHED_ID rows, and that a second call replaces them)
   procedure load_creates_and_updates_mappings;
   --%test(Test that p_load_a2w_by_location does not insert TS_CODE_OPENING into AT_PUBLISHED_ID when OPENING_SOURCE_OBJ = OBJ)
   procedure load_skips_obj_sourced_opening;
   --%test(Test that p_load_a2w_by_location reports a base-parameter mismatch via p_error_msg instead of raising)
   procedure load_reports_base_parameter_mismatch;
   --%test(Test that p_clear_a2w_ts_code removes a ts_code from every location/published_id it was mapped under)
   procedure clear_ts_code_removes_all_mappings;
   --%test(Test that p_set_a2w_num_tsids sets display_flag to F and notes a location with no published TS codes)
   procedure set_num_tsids_flips_flag_when_empty;
   --%test(Test that p_set_a2w_num_tsids leaves display_flag alone when published TS codes are present)
   procedure set_num_tsids_leaves_flag_when_present;
   --%test(Test that p_add_missing_a2w_rows creates exactly one AT_A2W_ATTRIBUTES row per location, even if called twice)
   procedure add_missing_rows_is_idempotent;
   --%test (Test CWMS_PUBLISHED_T type operations)
   procedure test_cwms_published_t;
   --%test (Test operations on AV_PUBLISHED_ID view)
   procedure test_av_published_id;

   procedure teardown;

   c_office_id       constant varchar2(3)  := '&&office_id';
   l_other_office_id varchar2(3) := case when c_office_id = 'SWT' then 'SPK' else 'SWT' end;
   c_user_id         constant varchar2(16) := 'UNIT_TEST';

   -- shared pool: one location that owns the TS IDs / rating spec, reused by ts_code /
   -- rating_spec_code across the per-scenario target locations below.
   c_shared_loc      constant varchar2(30) := 'TestA2WPkgPool';
   c_ts_id_elev      constant varchar2(60) := 'TestA2WPkgPool.Elev.Inst.1Hour.0.Test';
   c_ts_id_elev2     constant varchar2(60) := 'TestA2WPkgPool.Elev.Inst.1Hour.0.Test2';
   c_ts_id_stage     constant varchar2(60) := 'TestA2WPkgPool.Stage.Inst.1Hour.0.Test';
   c_ts_id_inflow    constant varchar2(60) := 'TestA2WPkgPool.Flow.Inst.1Hour.0.Test';
   c_template_id     constant varchar2(60)  := 'Elev;Stor.Test-A2WPkg-Linear';
   c_rating_spec_id  constant varchar2(120) := 'TestA2WPkgPool.Elev;Stor.Test-A2WPkg-Linear.Test';
   c_location_lvl_id constant varchar2(120) := 'TestA2WPkgPool.Elev.Const.0.Top of Normal';

   c_other_shared_loc      constant varchar2(30) := 'TestA2WPkgPool-other';
   c_other_ts_id_elev      constant varchar2(60) := 'TestA2WPkgPool-other.Elev.Inst.1Hour.0.Test';
   c_other_ts_id_stage     constant varchar2(60) := 'TestA2WPkgPool-other.Stage.Inst.1Hour.0.Test';
   c_other_ts_id_inflow    constant varchar2(60) := 'TestA2WPkgPool-other.Flow.Inst.1Hour.0.Test';
   c_other_rating_spec_id  constant varchar2(120) := 'TestA2WPkgPool-other.Elev;Stor.Test-A2WPkg-Linear.Test';
   c_other_location_lvl_id constant varchar2(120) := 'TestA2WPkgPool-other.Elev.Const.0.Top of Normal';

   -- one dedicated target location per scenario, so tests do not depend on run order
   c_loc_load              constant varchar2(30) := 'TestA2WPkgLoad';
   c_loc_opening           constant varchar2(30) := 'TestA2WPkgOpen';
   c_loc_mismatch          constant varchar2(30) := 'TestA2WPkgMismatch';
   c_loc_clear1            constant varchar2(30) := 'TestA2WPkgClear1';
   c_loc_clear2            constant varchar2(30) := 'TestA2WPkgClear2';
   c_loc_numtsids_empty    constant varchar2(30) := 'TestA2WPkgNum0';
   c_loc_numtsids_present  constant varchar2(30) := 'TestA2WPkgNum1';
   c_loc_missing           constant varchar2(30) := 'TestA2WPkgMissing';
end test_cwms_a2w;
/

show errors;

grant execute on test_cwms_a2w to cwms_user;
create or replace package body test_cwms_a2w as
   --------------------------------------------------------------------------------
   -- procedure call_load
   -- Thin wrapper around cwms_a2w.p_load_a2w_by_location that fills in NULL/default
   -- for the ~30 fields a given test does not care about.
   --------------------------------------------------------------------------------
   procedure call_load (
      p_location_id           in varchar2,
      p_display_flag          in varchar2,
      p_notes                 in varchar2,
      p_ts_code_elev          in number default null,
      p_ts_code_stage         in number default null,
      p_ts_code_inflow        in number default null,
      p_ts_code_opening       in number default null,
      p_opening_source_obj    in varchar2 default null,
      p_rating_code_elev_stor in number default null,
      p_error_msg             out varchar2)
   is
   begin
      cwms_a2w.p_load_a2w_by_location(
         p_db_office_id            => c_office_id,
         p_location_id             => p_location_id,
         p_display_flag            => p_display_flag,
         p_notes                   => p_notes,
         p_num_ts_codes            => 0,
         p_ts_code_elev            => p_ts_code_elev,
         p_ts_code_inflow          => p_ts_code_inflow,
         p_ts_code_outflow         => null,
         p_ts_code_sur_release     => null,
         p_ts_code_precip          => null,
         p_ts_code_stage           => p_ts_code_stage,
         p_ts_code_stor_drought    => null,
         p_ts_code_stor_flood      => null,
         p_ts_code_elev_tw         => null,
         p_ts_code_stage_tw        => null,
         p_ts_code_rule_curve_elev => null,
         p_ts_code_power_gen       => null,
         p_ts_code_temp_air        => null,
         p_ts_code_temp_water      => null,
         p_ts_code_do              => null,
         p_ts_code_ph              => null,
         p_ts_code_cond            => null,
         p_ts_code_wind_dir        => null,
         p_ts_code_wind_speed      => null,
         p_ts_code_volt            => null,
         p_ts_code_pct_flood       => null,
         p_ts_code_pct_con         => null,
         p_ts_code_irrad           => null,
         p_ts_code_evap            => null,
         p_rating_code_elev_stor   => p_rating_code_elev_stor,
         p_rating_code_elev_area   => null,
         p_rating_code_outlet_flow => null,
         p_ts_code_opening         => p_ts_code_opening,
         p_opening_source_obj      => p_opening_source_obj,
         p_lake_summary_tf         => 'F',
         p_error_msg               => p_error_msg);
   end call_load;
   --------------------------------------------------------------------------------
   -- procedure teardown
   --------------------------------------------------------------------------------
   procedure teardown
      is
      procedure drop_target_loc (p_location_id in varchar2)
         is
         l_location_code number;
      begin
         cwms_loc.delete_location(
            p_location_id    => p_location_id,
            p_delete_action  => cwms_util.delete_all,
            p_db_office_id   => c_office_id);
      exception
         when others then null;
      end drop_target_loc;
   begin
      drop_target_loc(c_loc_load);
      drop_target_loc(c_loc_opening);
      drop_target_loc(c_loc_mismatch);
      drop_target_loc(c_loc_clear1);
      drop_target_loc(c_loc_clear2);
      drop_target_loc(c_loc_numtsids_empty);
      drop_target_loc(c_loc_numtsids_present);
      drop_target_loc(c_loc_missing);

      delete from at_published_id;
      delete from at_location_level;
      
      begin
         cwms_rating.delete_specs(
            p_spec_id_mask   => c_rating_spec_id,
            p_delete_action  => cwms_util.delete_all,
            p_office_id_mask => c_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_rating.delete_templates(
            p_template_id_mask => c_template_id,
            p_delete_action    => cwms_util.delete_all,
            p_office_id_mask   => c_office_id);
      exception
         when others then null;
      end;

      begin
         cwms_ts.delete_ts(c_ts_id_elev, cwms_util.delete_all, c_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_ts.delete_ts(c_ts_id_elev2, cwms_util.delete_all, c_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_ts.delete_ts(c_ts_id_stage, cwms_util.delete_all, c_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_ts.delete_ts(c_ts_id_inflow, cwms_util.delete_all, c_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_loc.delete_location(
            p_location_id    => c_shared_loc,
            p_delete_action  => cwms_util.delete_all,
            p_db_office_id   => c_office_id);
      exception
         when others then null;
      end;
      
      begin
         cwms_rating.delete_specs(
            p_spec_id_mask   => c_rating_spec_id,
            p_delete_action  => cwms_util.delete_all,
            p_office_id_mask => c_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_rating.delete_templates(
            p_template_id_mask => c_template_id,
            p_delete_action    => cwms_util.delete_all,
            p_office_id_mask   => c_office_id);
      exception
         when others then null;
      end;

      begin
         cwms_ts.delete_ts(c_other_ts_id_elev, cwms_util.delete_all, l_other_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_ts.delete_ts(c_other_ts_id_stage, cwms_util.delete_all, l_other_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_ts.delete_ts(c_other_ts_id_inflow, cwms_util.delete_all, l_other_office_id);
      exception
         when others then null;
      end;
      begin
         cwms_loc.delete_location(
            p_location_id    => c_other_shared_loc,
            p_delete_action  => cwms_util.delete_all,
            p_db_office_id   => l_other_office_id);
      exception
         when others then null;
      end;
      commit;
   exception
      when others then null;
   end teardown;
   --------------------------------------------------------------------------------
   -- procedure setup
   --------------------------------------------------------------------------------
   procedure setup
      is
      l_errors clob;
      l_xml clob;
      c_xml constant clob := '
<ratings xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.hec.usace.army.mil/xmlSchema/cwms/Ratings.xsd">
  <rating-template office-id="$office-id">
    <parameters-id>Elev;Stor</parameters-id>
    <version>Test-A2WPkg-Linear</version>
    <ind-parameter-specs>
      <ind-parameter-spec position="1">
        <parameter>Elev</parameter>
        <in-range-method>LINEAR</in-range-method>
        <out-range-low-method>LINEAR</out-range-low-method>
        <out-range-high-method>LINEAR</out-range-high-method>
      </ind-parameter-spec>
    </ind-parameter-specs>
    <dep-parameter>Stor</dep-parameter>
    <description>Elevation-Storage rating for unit tests</description>
  </rating-template>
  <rating-spec office-id="$office-id">
    <rating-spec-id>$rating-spec-id</rating-spec-id>
    <template-id>Elev;Stor.Test-A2WPkg-Linear</template-id>
    <location-id>$location-id</location-id>
    <version>Test</version>
    <source-agency/>
    <in-range-method>LINEAR</in-range-method>
    <out-range-low-method>LINEAR</out-range-low-method>
    <out-range-high-method>LINEAR</out-range-high-method>
    <active>true</active>
    <auto-update>false</auto-update>
    <auto-activate>false</auto-activate>
    <auto-migrate-extension>false</auto-migrate-extension>
    <ind-rounding-specs>
      <ind-rounding-spec position="1">3333456784</ind-rounding-spec>
    </ind-rounding-specs>
    <dep-rounding-spec>4444444444</dep-rounding-spec>
    <description>Unit test rating spec</description>
  </rating-spec>
</ratings>';
   begin
      teardown;

      cwms_msg.create_queues(l_other_office_id);

      -- shared pool location + TS IDs + rating spec
      cwms_loc.store_location(
         p_location_id    => c_shared_loc,
         p_active         => 'T',
         p_db_office_id   => c_office_id);

      cwms_loc.store_location(
         p_location_id    => c_other_shared_loc,
         p_active         => 'T',
         p_db_office_id   => l_other_office_id);

      cwms_ts.create_ts(c_office_id, c_ts_id_elev);
      cwms_ts.create_ts(c_office_id, c_ts_id_elev2);
      cwms_ts.create_ts(c_office_id, c_ts_id_stage);
      cwms_ts.create_ts(c_office_id, c_ts_id_inflow);

      cwms_ts.create_ts(l_other_office_id, c_other_ts_id_elev);
      cwms_ts.create_ts(l_other_office_id, c_other_ts_id_stage);
      cwms_ts.create_ts(l_other_office_id, c_other_ts_id_inflow);

      l_xml := replace(c_xml, '$office-id', c_office_id);
      l_xml := replace(l_xml, '$location-id', c_shared_loc);
      l_xml := replace(l_xml, '$rating-spec-id', c_rating_spec_id);

      cwms_rating.store_ratings_xml(
         p_errors         => l_errors,
         p_xml            => l_xml,
         p_fail_if_exists => 'F',
         p_replace_base   => 'T');
      ut.expect(l_errors).to_be_null;

      l_xml := replace(c_xml, '$office-id', l_other_office_id);
      l_xml := replace(l_xml, '$location-id', c_other_shared_loc);
      l_xml := replace(l_xml, '$rating-spec-id', c_other_rating_spec_id);

      cwms_rating.store_ratings_xml(
         p_errors         => l_errors,
         p_xml            => l_xml,
         p_fail_if_exists => 'F',
         p_replace_base   => 'T');
      ut.expect(l_errors).to_be_null;
      
      cwms_level.store_location_level(
         p_location_level_id => c_location_lvl_id,
         p_level_value       => 754.6,
         p_level_units       => 'ft',
         p_effective_date    => date '1900-01-01',
         p_timezone_id       => 'UTC',
         p_office_id         => c_office_id);
      
      cwms_level.store_location_level(
         p_location_level_id => c_other_location_lvl_id,
         p_level_value       => 754.6,
         p_level_units       => 'ft',
         p_effective_date    => date '1900-01-01',
         p_timezone_id       => 'UTC',
         p_office_id         => l_other_office_id);

      -- one bare target location per scenario (no TS IDs of their own - AT_PUBLISHED_ID
      -- only requires the ts_code to exist somewhere, not that it belongs to this location)
      cwms_loc.store_location(p_location_id => c_loc_load, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_opening, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_mismatch, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_clear1, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_clear2, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_numtsids_empty, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_numtsids_present, p_active => 'T', p_db_office_id => c_office_id);
      cwms_loc.store_location(p_location_id => c_loc_missing, p_active => 'T', p_db_office_id => c_office_id);

      commit;
   end setup;
   --------------------------------------------------------------------------------
   -- procedure load_creates_and_updates_mappings
   --------------------------------------------------------------------------------
   procedure load_creates_and_updates_mappings
      is
      l_error_msg         varchar2(4000);
      l_location_code     number;
      l_ts_code_elev      number;
      l_ts_code_stage     number;
      l_rating_spec_code  number;
      l_notes             varchar2(4000);
      l_display_flag      varchar2(1);
      l_mapped_code       number;
      l_count             integer;
   begin
      l_location_code := cwms_loc.get_location_code(c_office_id, c_loc_load);
      l_ts_code_elev := cwms_ts.get_ts_code(c_ts_id_elev, c_office_id);
      l_ts_code_stage := cwms_ts.get_ts_code(c_ts_id_stage, c_office_id);

      select rating_spec_code into l_rating_spec_code
        from av_rating_spec
       where rating_id = c_rating_spec_id and office_id = c_office_id;

      ------------------------------------------------------------------
      -- phase 1: initial save - elev TS + elev-stor rating
      ------------------------------------------------------------------
      call_load(
         p_location_id           => c_loc_load,
         p_display_flag          => 'T',
         p_notes                 => 'initial notes',
         p_ts_code_elev          => l_ts_code_elev,
         p_rating_code_elev_stor => l_rating_spec_code,
         p_error_msg             => l_error_msg);
      commit;

      ut.expect(l_error_msg).to_be_null;

      select notes, display_flag into l_notes, l_display_flag
        from at_a2w_attributes where location_code = l_location_code;
      ut.expect(l_notes).to_equal('initial notes');
      ut.expect(l_display_flag).to_equal('T');

      select object_code into l_mapped_code
        from at_published_id where location_code = l_location_code and namespace = 'PUBLISHED' and object_type = 'TIMESERIES' and published_id = 'TS_ELEV';
      ut.expect(l_mapped_code).to_equal(l_ts_code_elev);

      select object_code into l_mapped_code
        from at_published_id where location_code = l_location_code and namespace = 'PUBLISHED' and object_type = 'RATING' and published_id = 'RATING_ELEV_STOR';
      ut.expect(l_mapped_code).to_equal(l_rating_spec_code);

      ------------------------------------------------------------------
      -- phase 2: re-save - elev TS cleared, stage TS set instead, rating cleared.
      -- proves the delete-then-insert-if-not-null pattern replaces old mappings
      -- rather than leaving stale rows behind.
      ------------------------------------------------------------------
      call_load(
         p_location_id   => c_loc_load,
         p_display_flag  => 'F',
         p_notes         => 'updated notes',
         p_ts_code_stage => l_ts_code_stage,
         p_error_msg     => l_error_msg);
      commit;

      ut.expect(l_error_msg).to_be_null;

      select notes, display_flag into l_notes, l_display_flag
        from at_a2w_attributes where location_code = l_location_code;
      ut.expect(l_notes).to_equal('updated notes');
      ut.expect(l_display_flag).to_equal('F');

      select count(*) into l_count
        from at_published_id where location_code = l_location_code and namespace = 'PUBLISHED' and object_type = 'TIMESERIES' and published_id = 'TS_ELEV';
      ut.expect(l_count).to_equal(0);

      select object_code into l_mapped_code
        from at_published_id where location_code = l_location_code and namespace = 'PUBLISHED' and object_type = 'TIMESERIES' and published_id = 'TS_STAGE';
      ut.expect(l_mapped_code).to_equal(l_ts_code_stage);

      select count(*) into l_count
        from at_published_id where location_code = l_location_code and namespace = 'PUBLISHED' and object_type = 'RATING' and published_id = 'RATING_ELEV_STOR';
      ut.expect(l_count).to_equal(0);
   end load_creates_and_updates_mappings;
   --------------------------------------------------------------------------------
   -- procedure load_skips_obj_sourced_opening
   --------------------------------------------------------------------------------
   procedure load_skips_obj_sourced_opening
      is
      l_error_msg          varchar2(4000);
      l_location_code      number;
      l_count              integer;
      l_opening_source_obj varchar2(5);
   begin
      l_location_code := cwms_loc.get_location_code(c_office_id, c_loc_opening);

      call_load(
         p_location_id        => c_loc_opening,
         p_display_flag       => 'T',
         p_notes              => null,
         p_ts_code_opening    => 999999999,
         p_opening_source_obj => 'OBJ',
         p_error_msg          => l_error_msg);
      commit;

      ut.expect(l_error_msg).to_be_null;

      select count(*) into l_count
        from at_published_id where location_code = l_location_code and namespace = 'PUBLISHED' and object_type = 'TIMESERIES' and published_id = 'TS_OPENING';
      ut.expect(l_count).to_equal(0);

      select opening_source_obj into l_opening_source_obj
        from at_a2w_attributes where location_code = l_location_code;
      ut.expect(l_opening_source_obj).to_equal('OBJ');
   end load_skips_obj_sourced_opening;
   --------------------------------------------------------------------------------
   -- procedure load_reports_base_parameter_mismatch
   --------------------------------------------------------------------------------
   procedure load_reports_base_parameter_mismatch
      is
      l_error_msg varchar2(4000);
   begin
      -- The TS_ELEV published base parameter is Elev, but this passes a Stage ts_code.
      -- AT_PUBLISHED_TS_T01 should reject it, and the WHEN OTHERS handler in
      -- p_load_a2w_by_location should turn that into an error message rather than an
      -- unhandled exception.
      call_load(
         p_location_id  => c_loc_mismatch,
         p_display_flag => 'T',
         p_notes        => null,
         p_ts_code_elev => cwms_ts.get_ts_code(c_ts_id_stage, c_office_id),
         p_error_msg    => l_error_msg);
      commit;

      ut.expect(l_error_msg).to_be_not_null;
   end load_reports_base_parameter_mismatch;
   --------------------------------------------------------------------------------
   -- procedure clear_ts_code_removes_all_mappings
   --------------------------------------------------------------------------------
   procedure clear_ts_code_removes_all_mappings
      is
      l_ts_code number;
      l_count   integer;
   begin
      l_ts_code := cwms_ts.get_ts_code(c_ts_id_inflow, c_office_id);

      cwms_published.set_published_id_mapping(cwms_loc.get_location_code(c_office_id, c_loc_clear1), 'PUBLISHED', 'TS_INFLOW', l_ts_code);
      cwms_published.set_published_id_mapping(cwms_loc.get_location_code(c_office_id, c_loc_clear2), 'PUBLISHED', 'TS_OUTFLOW', l_ts_code);
      commit;

      cwms_a2w.p_clear_a2w_ts_code(p_ts_code => l_ts_code);
      commit;

      select count(*) into l_count from at_published_id where object_code = l_ts_code;
      ut.expect(l_count).to_equal(0);
   end clear_ts_code_removes_all_mappings;
   --------------------------------------------------------------------------------
   -- procedure set_num_tsids_flips_flag_when_empty
   --------------------------------------------------------------------------------
   procedure set_num_tsids_flips_flag_when_empty
      is
      l_location_code number;
      l_notes         varchar2(4000);
      l_display_flag  varchar2(1);
   begin
      l_location_code := cwms_loc.get_location_code(c_office_id, c_loc_numtsids_empty);

      insert into at_a2w_attributes (location_code, date_refreshed, notes, display_flag)
      values (l_location_code, trunc(sysdate), 'before', 'T');
      commit;

      cwms_a2w.p_set_a2w_num_tsids(
         p_db_office_id  => c_office_id,
         p_location_code => l_location_code,
         p_user_id       => c_user_id);
      commit;

      select notes, display_flag into l_notes, l_display_flag
        from at_a2w_attributes where location_code = l_location_code;

      ut.expect(l_display_flag).to_equal('F');
      ut.expect(l_notes).to_be_like('%no TS IDs selected%');
   end set_num_tsids_flips_flag_when_empty;
   --------------------------------------------------------------------------------
   -- procedure set_num_tsids_leaves_flag_when_present
   --------------------------------------------------------------------------------
   procedure set_num_tsids_leaves_flag_when_present
      is
      l_location_code number;
      l_display_flag  varchar2(1);
      l_notes         varchar2(4000);
   begin
      l_location_code := cwms_loc.get_location_code(c_office_id, c_loc_numtsids_present);

      insert into at_a2w_attributes (location_code, date_refreshed, notes, display_flag)
      values (l_location_code, trunc(sysdate), 'before', 'T');

      cwms_published.set_published_id_mapping(l_location_code, 'PUBLISHED', 'TS_ELEV', cwms_ts.get_ts_code(c_ts_id_elev, c_office_id));
      commit;

      cwms_a2w.p_set_a2w_num_tsids(
         p_db_office_id  => c_office_id,
         p_location_code => l_location_code,
         p_user_id       => c_user_id);
      commit;

      select display_flag, notes into l_display_flag, l_notes
        from at_a2w_attributes where location_code = l_location_code;

      ut.expect(l_display_flag).to_equal('T');
      ut.expect(l_notes).to_be_like('%updated via CMA on%');
   end set_num_tsids_leaves_flag_when_present;
   --------------------------------------------------------------------------------
   -- procedure add_missing_rows_is_idempotent
   --------------------------------------------------------------------------------
   procedure add_missing_rows_is_idempotent
      is
      l_location_code number;
      l_count         integer;
   begin
      l_location_code := cwms_loc.get_location_code(c_office_id, c_loc_missing);

      select count(*) into l_count from at_a2w_attributes where location_code = l_location_code;
      ut.expect(l_count).to_equal(0);

      cwms_a2w.p_add_missing_a2w_rows(
         p_db_office_id  => c_office_id,
         p_location_code => l_location_code,
         p_user_id       => c_user_id);
      commit;

      select count(*) into l_count from at_a2w_attributes where location_code = l_location_code;
      ut.expect(l_count).to_equal(1);

      -- calling again for the same, now-registered location must not error or duplicate
      cwms_a2w.p_add_missing_a2w_rows(
         p_db_office_id  => c_office_id,
         p_location_code => l_location_code,
         p_user_id       => c_user_id);
      commit;

      select count(*) into l_count from at_a2w_attributes where location_code = l_location_code;
      ut.expect(l_count).to_equal(1);
   end add_missing_rows_is_idempotent;
   --------------------------------------------------------------------------------
   -- procedure test_cwms_published_t
   --------------------------------------------------------------------------------
   procedure test_cwms_published_t
   is
      l_published_ids_1 published_id_tab_t := published_id_tab_t();
      l_published_ids_2 published_id_tab_t := published_id_tab_t();
      l_published_ids_3 published_id_tab_t;
      l_location_code   av_published_id.location_code%type;
      l_location_id     av_published_id.location_id%type;
      l_object_code     av_published_id.object_code%type;
      l_object_id       av_published_id.object_id%type;
   begin
      ---------------------------------------
      -- clear any previous published info --
      ---------------------------------------
      cwms_published.delete_published_id_mappings(cwms_published.get_published_id_mappings('*', '*', '*', '*'));
      ------------------------------------------------------
      -- add a location level record in CWMS_PUBLISHED_ID --
      ------------------------------------------------------
      begin
         insert
           into cwms_published_id
                (ID_TYPE,
                 ID_PARAMETER,
                 NAMESPACE,
                 PUBLIC_NAME,
                 BASE_PARAMETER_CODE)
         values ('LOCATION_LEVEL',
                 'ELEV_TOP_OF_NORMAL',
                 'PUBLISHED',
                 'Top of Normal Pool Elevation',
                 10 /*Elev*/) ;
      exception
         when others then
            -- -1 = already exists 
            if sqlcode != -1 then raise; end if;
      end;
      -----------------------------------------------------------
      -- create l_published_ids_1 using constructor from codes --
      -----------------------------------------------------------
      l_published_ids_1.extend(3);
      select location_code,
             ts_code
        into l_location_code,
             l_object_code
        from av_cwms_ts_id
       where db_office_id = c_office_id
         and cwms_ts_id = c_ts_id_elev;
         
      l_published_ids_1(1) := published_id_t(
         l_location_code,
         'PUBLISHED',
         'TS_ELEV',
         l_object_code);
         
      select rating_spec_code
        into l_object_code
        from av_rating_spec
       where office_id = c_office_id
         and rating_id = c_rating_spec_id
         and aliased_item is null;
        
      l_published_ids_1(2) := published_id_t(
         l_location_code,
         'PUBLISHED',
         'RATING_ELEV_STOR',
         l_object_code);
         
      select distinct
             location_level_code
        into l_object_code
        from av_location_level
       where office_id = c_office_id
         and location_level_id = c_location_lvl_id;
         
      l_published_ids_1(3) := published_id_t(
         l_location_code,
         'PUBLISHED',
         'LEVEL_ELEV_TOP_OF_NORMAL',
         l_object_code);
      ---------------------------------------------------------
      -- create l_published_ids_2 using constructor from IDs --
      ---------------------------------------------------------
      l_published_ids_2.extend(3);
      
      l_published_ids_2(1) := published_id_t(
         c_office_id,
         c_shared_loc,
         'PUBLISHED',
         'TS_ELEV',
         c_ts_id_elev);

      l_published_ids_2(2) := published_id_t(
         c_office_id,
         c_shared_loc,
         'PUBLISHED',
         'RATING_ELEV_STOR',
         c_rating_spec_id);

      l_published_ids_2(3) := published_id_t(
         c_office_id,
         c_shared_loc,
         'PUBLISHED',
         'LEVEL_ELEV_TOP_OF_NORMAL',
         c_location_lvl_id);
      ----------------------------------------------------
      -- compare l_published_ids_2 to l_published_ids_1 --
      ----------------------------------------------------
      for i in 1..3 loop
         ut.expect(l_published_ids_2(i).location_code).to_equal(l_published_ids_1(i).location_code);
         ut.expect(l_published_ids_2(i).object_code).to_equal(l_published_ids_1(i).object_code);
         ut.expect(l_published_ids_2(i).base_parameter_code).to_equal(l_published_ids_1(i).base_parameter_code);
         ut.expect(l_published_ids_2(i).public_name).to_equal(l_published_ids_1(i).public_name);
         ut.expect(l_published_ids_2(i).object_type).to_equal(l_published_ids_1(i).object_type);
      end loop;
      ----------------------------------------------
      -- store and retrieve published id mappings --
      ----------------------------------------------
      cwms_published.set_published_id_mappings(l_published_ids_1);
      l_published_ids_3 := cwms_published.get_published_id_mappings('*', '*', '*', '*');
      ----------------------------------------------------
      -- compare l_published_ids_3 to l_published_ids_1 --
      ----------------------------------------------------
      ut.expect(l_published_ids_3.count).to_equal(l_published_ids_1.count);
      for i in 1..3 loop
         -- don't depend on l_published_ids_3 to be in the same order
         for j in 1..4 loop
            ut.expect(j).to_be_less_than(4);
            if l_published_ids_3(j).published_id = l_published_ids_1(i).published_id then
               ut.expect(l_published_ids_3(j).location_code).to_equal(l_published_ids_1(i).location_code);
               ut.expect(l_published_ids_3(j).object_code).to_equal(l_published_ids_1(i).object_code);
               ut.expect(l_published_ids_3(j).base_parameter_code).to_equal(l_published_ids_1(i).base_parameter_code);
               ut.expect(l_published_ids_3(j).public_name).to_equal(l_published_ids_1(i).public_name);
               ut.expect(l_published_ids_3(j).object_type).to_equal(l_published_ids_1(i).object_type);
               exit;
            end if;
         end loop;
      end loop;
      ----------------------------
      -- verify delete mappings --
      ----------------------------
      cwms_published.delete_published_id_mappings(cwms_published.get_published_id_mappings);
      l_published_ids_3 := cwms_published.get_published_id_mappings;
      ut.expect(l_published_ids_3.count).to_equal(0);
      ---------------------------------------------------
      -- verify cannot set mappings for another office --
      ---------------------------------------------------
      l_published_ids_2.delete;
      l_published_ids_2.extend;
      ut.expect(l_published_ids_2.count).to_equal(1);

      l_published_ids_2(1) := published_id_t(
         l_other_office_id,
         c_other_shared_loc,
         'PUBLISHED',
         'TS_ELEV',
         c_other_ts_id_elev);

      begin
         cwms_published.set_published_id_mappings(l_published_ids_2);
         cwms_err.raise('ERROR', 'Expected exception not raised');
      exception
         when others then
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Cannot set mapping for a location belonging to another office%');
      end;
      ------------------------------------------------
      -- verify can get mappings for another office --
      ------------------------------------------------
      l_location_code := cwms_loc.get_location_code(l_other_office_id, c_other_shared_loc);

      select ts_code into l_object_code from av_cwms_ts_id
       where db_office_id = l_other_office_id and cwms_ts_id = c_other_ts_id_elev;

      insert into at_published_id (location_code, namespace, published_id, object_type, obj_code_ts)
      values (l_location_code, 'PUBLISHED', 'TS_ELEV', 'TIMESERIES', l_object_code);      

      select rating_spec_code into l_object_code from av_rating_spec
      where office_id = l_other_office_id and rating_id = c_other_rating_spec_id;

      insert into at_published_id (location_code, namespace, published_id, object_type, obj_code_rat)
      values (l_location_code, 'PUBLISHED', 'RATING_ELEV_STOR', 'RATING', l_object_code);      

      select min(location_level_code) into l_object_code from av_location_level
       where office_id = l_other_office_id and location_level_id = c_other_location_lvl_id and attribute_id is null;

      insert into at_published_id (location_code, namespace, published_id, object_type, obj_code_lvl)
      values (l_location_code, 'PUBLISHED', 'LEVEL_ELEV_TOP_OF_NORMAL', 'LOCATION_LEVEL', l_object_code);      
      
      commit;

      l_published_ids_3 := cwms_published.get_published_id_mappings('*', '*', '*', '*');
      ut.expect(l_published_ids_3.count).to_equal(3);
      for i in 1..3 loop
         ut.expect(l_published_ids_3(i).office_id).to_equal(l_other_office_id);
      end loop;
      -----------------------------------------------------
      -- verify can't delete mappings for another office --
      -----------------------------------------------------
      begin
         cwms_published.delete_published_id_mappings(l_published_ids_3);
         cwms_err.raise('ERROR', 'Expected exception not raised');
      exception
         when others then
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Cannot delete mapping for a location belonging to another office%');
      end;

   end test_cwms_published_t;
   --------------------------------------------------------------------------------
   -- procedure test_av_published_id
   --------------------------------------------------------------------------------
   procedure test_av_published_id
   is
      l_published_ids_1 published_id_tab_t;
      l_published_ids_2 published_id_tab_t;
      l_location_code   av_published_id.location_code%type;
      l_location_id     av_published_id.location_id%type;
      l_object_code     av_published_id.object_code%type;
      l_object_id       av_published_id.object_id%type;
   begin
      l_location_code := cwms_loc.get_location_code(c_office_id, c_shared_loc);
      /*

      When inserting into AV_PUBLISHED_ID, only four pieces of information are allowed, and all four are required:

         1. Location:     location code xor office ID and location ID
         2. Namespace:    e.g., 'PUBLISHED', 'REGI'
         3. Published ID: e.g., 'TS_ELEV', 'RATING_ELEV_STOR', 'LEVEL_ELEV_TOP_OF_NORMAL'
         4. Object:       code xor ID for time series, rating, or location level

         Over-specifying the location or object (by specifying codes *and* IDs) raises an exception

      When updating AV_PUBLISHED_ID, only the object (code xor ID) is allowed / required

      NOTE: As in any raw SQL, if you underspecify the rows to update or delete, all rows matching the WHERE
           clause will be affected. There are no guardrails for updates or deletes except the following:

         1. Trying to modify rows for other offices raises an exception (applies also to inserts)
            CAVEAT: If the user's current office is set to 'CWMS', rows for any office may be modified.

         2. Objects are type-specific (e.g., specifying a rating object for a published ID that is not a
            RATING type raises an exception)

         3. Objects are base_parameter-specific (e.g., specifying a Stage time series for published ID that
            has a base parameter of 'Elev' raises an exception)

      It is possible to delete all rows for the user's office in a single statement, whether intended or not.

      It is also possible to update all elevation time series rows for all namespaces for the user's office 
      to a single time series in one statement, whether intended or not.

      */
      -----------------------------------
      -- test valid inserts with codes --
      -----------------------------------
      select ts_code into l_object_code from av_cwms_ts_id
       where db_office_id = c_office_id and cwms_ts_id = c_ts_id_elev;

      insert into av_published_id (location_code, namespace, published_id, object_code)
       values (l_location_code, 'PUBLISHED', 'TS_ELEV', l_object_code);

      select rating_spec_code into l_object_code from av_rating_spec
      where office_id = c_office_id and rating_id = c_rating_spec_id;

      insert into av_published_id (location_code, namespace, published_id, object_code)
       values (l_location_code, 'PUBLISHED', 'RATING_ELEV_STOR', l_object_code);

      select min(location_level_code) into l_object_code from av_location_level
       where office_id = c_office_id and location_level_id = c_location_lvl_id and attribute_id is null;

      insert into av_published_id (location_code, namespace, published_id, object_code)
       values (l_location_code, 'PUBLISHED', 'LEVEL_ELEV_TOP_OF_NORMAL', l_object_code);

      l_published_ids_1 := cwms_published.get_published_id_mappings;
      ut.expect(l_published_ids_1.count).to_equal(3);
      ---------------------------------
      -- test valid inserts with IDs --
      ---------------------------------
      cwms_published.delete_published_id_mappings(cwms_published.get_published_id_mappings);
      insert into av_published_id (office_id, location_id, namespace, published_id, object_id)
       values (l_published_ids_1(1).office_id, l_published_ids_1(1).location_id, 'PUBLISHED', 'TS_ELEV', c_ts_id_elev);

      insert into av_published_id (office_id, location_id, namespace, published_id, object_id)
       values (l_published_ids_1(2).office_id, l_published_ids_1(2).location_id, 'PUBLISHED', 'RATING_ELEV_STOR', c_rating_spec_id);

      insert into av_published_id (office_id, location_id, namespace, published_id, object_id)
       values (l_published_ids_1(3).office_id, l_published_ids_1(3).location_id, 'PUBLISHED', 'LEVEL_ELEV_TOP_OF_NORMAL', c_location_lvl_id);

      l_published_ids_2 := cwms_published.get_published_id_mappings;
      ut.expect(l_published_ids_2.count).to_equal(3);
      ------------------------
      -- test valid updates --
      ------------------------
      update av_published_id
         set object_code = cwms_ts.get_ts_code(c_ts_id_elev2, c_office_id)
       where office_id = c_office_id
         and location_id = c_shared_loc
         and namespace = 'PUBLISHED'
         and published_id = 'TS_ELEV';
      
      select object_code, object_id
        into l_object_code, l_object_id
        from av_published_id
       where office_id = c_office_id and namespace = 'PUBLISHED' and published_id = 'TS_ELEV';

      dbms_output.put_line(l_object_code||chr(9)||l_object_id);

      update av_published_id
         set object_id = c_ts_id_elev
       where office_id = c_office_id
         and location_id = c_shared_loc
         and namespace = 'PUBLISHED'
         and published_id = 'TS_ELEV';
      
      select object_code, object_id
        into l_object_code, l_object_id
        from av_published_id
       where office_id = c_office_id and namespace = 'PUBLISHED' and published_id = 'TS_ELEV';

      dbms_output.put_line(l_object_code||chr(9)||l_object_id);
      --------------------------
      -- test invalid updates --
      --------------------------
      begin
         update av_published_id
            set object_type = 'RATING'
         where office_id = c_office_id
            and location_id = c_shared_loc
            and namespace = 'PUBLISHED'
            and published_id = 'TS_ELEV';
         cwms_err.raise('ERROR', 'Expected exception not raised');
      exception
         when others then
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Only object_code or object_id is allowed to be updated%');
      end;
      begin
         update av_published_id
         set object_id = c_ts_id_elev
         where office_id = c_office_id
            and location_id = c_shared_loc
            and namespace = 'PUBLISHED'
            and published_id = 'TS_ELEV';
         cwms_err.raise('ERROR', 'Expected exception not raised');
      exception
         when others then
            ---------------------------------------------------------------------------
            -- since :new fields get set to :old values (instead of NULL) in trigger --
            -- when values aren't specified, there's no way to tell the difference.  --
            ---------------------------------------------------------------------------
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Published object either not specified or unchanged on update%');
      end;
      ------------------
      -- test deletes --
      ------------------
      delete from av_published_id
       where office_id = c_office_id
         and location_id = c_shared_loc
         and namespace = 'PUBLISHED'
         and published_id = 'TS_ELEV';

      l_published_ids_2 := cwms_published.get_published_id_mappings;
      ut.expect(l_published_ids_2.count).to_equal(2);

      delete from av_published_id
       where office_id = c_office_id
         and location_id = c_shared_loc
         and namespace = 'PUBLISHED';

      l_published_ids_2 := cwms_published.get_published_id_mappings;
      ut.expect(l_published_ids_2.count).to_equal(0);
      --------------------------
      -- test invalid inserts --
      --------------------------
      begin
         insert into av_published_id (office_id, location_id, namespace, published_id, object_type, object_id)
         values (l_published_ids_1(1).office_id, l_published_ids_1(1).location_id, 'PUBLISHED', 'TS_ELEV', 'TIMESERIES', c_ts_id_elev);
      exception
         when others then
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Object type specified on insert%');
      end;
      begin
         insert into av_published_id (office_id, location_id, namespace, published_id, base_parameter_id, object_id)
         values (l_published_ids_1(1).office_id, l_published_ids_1(1).location_id, 'PUBLISHED', 'TS_ELEV', 'Elev', c_ts_id_elev);
      exception
         when others then
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Base parameter code or ID specified on insert%');
      end;
      begin
         insert into av_published_id (office_id, location_id, namespace, published_id, public_name, object_id)
         values (l_published_ids_1(1).office_id, l_published_ids_1(1).location_id, 'PUBLISHED', 'TS_ELEV', 'Elevation Time Series', c_ts_id_elev);
      exception
         when others then
            ut.expect(dbms_utility.format_error_stack).to_be_like('%Public name specified on insert%');
      end;

   end test_av_published_id;

end test_cwms_a2w;
/

show errors;
