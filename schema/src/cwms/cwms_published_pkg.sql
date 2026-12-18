create or replace package cwms_published
   /**
    * Maintains the AT_PUBLISHED_ID table.
    */
is

   /**
    * Maps a published item code to the speciried location, namespace, and published_id
    * If the record already exists, it will be updated.
    *
    * @param p_location_code the location code
    * @param p_namespace the namespace
    * @param p_published_id the published id
    * @param p_object_code the object code (ts_code, rating_spec_code, or (normal or virtual) location_level_code)
    */
   procedure set_published_id_mapping (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type,
      p_object_code   in at_published_id.object_code%type);

   /**
    * Maps a published item code to the speciried location, namespace, and published_id
    * If the record already exists, it will be updated.
    *
    * @param p_published_id The published_id object to use
    */
   procedure set_published_id_mapping(
      p_published_id in published_id_t
   );
      
   /**
    * Maps published item codes to speciried locations, namespaces, and published_ids
    * If any record already exists, it will be updated.
    *
    * @param p_published_ids The published_id objects to use
    */
   procedure set_published_id_mappings(
      p_published_ids in published_id_tab_t
   );

   /**
    * Returns the mapped item code for a specified location, namespace, and published_id.
    *
    * @param p_location_code the location code
    * @param p_namespace the namespace
    * @param p_published_id the published id
    *
    * @return the mapped item code, or NULL if not found
    */
   function get_published_id_mapping (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type)
      return at_published_id.object_code%type;

   /**
    * Returns published item mappings for specied locations, namespaces, and published_ids.cursor.
    *
    * All parameters take glob-style wildcards '*', and '?' instead of sql-style wildcards '%' and '_'
    * for matching. Nulls are not allowed except for p_office_ids, as mentioned below.
    *
    * @param p_office_ids    The office ids to match. If not specified or null, the sessions user's default office will be used
    * @param p_location_ids  The location ids to match. If not specified, all location ids will be matched.
    * @param p_namespaces    The namespaces to match. If not specified, all namespaces will be matched.
    * @param p_published_ids The published ids to match. If not specified, all published ids will be matched.
    *
    * @return All published item mappings that match the specified inputs
    */
   function get_published_id_mappings(
      p_office_ids    in varchar2 default null,
      p_location_ids  in varchar2 default '*',
      p_namespaces    in varchar2 default '*',
      p_published_ids in varchar2 default '*')
      return published_id_tab_t;

   /**
    * Deletes a mapped item code for a specified location, namespace, and published_id.
    *
    * @param p_location_code the location code
    * @param p_namespace the namespace
    * @param p_published_id the published id
    * @param p_object_type the object type ('TIMESERIES', 'RATING', or 'LOCATION_LEVEL')
    */
   procedure delete_published_id_mapping (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type);

   /**
    * Deletes a published item mapping
    *
    * @param p_published_id The published_id object to use
    */
   procedure delete_published_id_mapping(
      p_published_id in published_id_t
   );

   /**
    * Deletes published item mappings.
    *
    * @param p_published_ids The published_id objects to use
    */
   procedure delete_published_id_mappings(
      p_published_ids in published_id_tab_t
   );

end cwms_published;
/

show errors
