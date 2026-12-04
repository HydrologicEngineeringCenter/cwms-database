create or replace package cwms_published
   /**
    * Maintains the AT_PUBLISHED_ID table.
    */
is

   /*
    * Sets the published code for a speicified location, namespace, published_id, and object_type.
    * If the record already exists, it will be updated.
    *
    * @param p_location_code the location code
    * @param p_namespace the namespace
    * @param p_published_id the published id
    * @param p_object_type the object type ('TIMESERIES', 'RATING', or 'LOCATION_LEVEL')
    * @param p_object_code the object code (ts_code, rating_spec_code, or (normal or virtual) location_level_code)
    */
   procedure set_published_id_code (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type,
      p_object_type   in at_published_id.object_type%type,
      p_object_code   in at_published_id.object_code%type);

   /**
    * Returns the published code for a specified location, namespace, published_id, and object_type.
    *
    * @param p_location_code the location code
    * @param p_namespace the namespace
    * @param p_published_id the published id
    * @param p_object_type the object type ('TIMESERIES', 'RATING', or 'LOCATION_LEVEL')
    * @return the published_code, or NULL if not found
    */
   function get_published_id_code (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type,
      p_object_type   in at_published_id.object_type%type)
      return at_published_id.object_code%type;

   /**
    * Deletes a published id record for a specified location, namespace, published_id, and object_type.
    *
    * @param p_location_code the location code
    * @param p_namespace the namespace
    * @param p_published_id the published id
    * @param p_object_type the object type ('TIMESERIES', 'RATING', or 'LOCATION_LEVEL')
    */
   procedure delete_published_id_code (
      p_location_code in at_published_id.location_code%type,
      p_namespace     in at_published_id.namespace%type,
      p_published_id  in at_published_id.published_id%type, 
      p_object_type   in at_published_id.object_type%type);

end cwms_published;
/

show errors
