create or replace type published_id_t
/**
 * Holds information for a published object
 *
 * @member location_code The numeric key of the location for the published object
 * @member namespace     The namespace the object is publshed under
 * @member published_id  The identifier the object is published as
 * @member object_code   The numeric key for the published object
 */
as object (
   location_code number(14),
   namespace     varchar2(32),
   published_id  varchar2(24),
   object_code   number(14),
   /**
    * Constructor from text idendifiers (names)
    *
    * @param p_office_id    The name of the office that owns the location or the published object
    * @param p_location_id  The name of the location for the published object
    * @param p_namespace    The namespace the object is publshed under
    * @param p_published_id The identifier the object is published as
    * @param p_object_id    The type-dependent name of the object being published
    */
   constructor function published_id_t(
      p_office_id    in varchar2,
      p_location_id  in varchar2,
      p_namespace    in varchar2,
      p_published_id in varchar2,
      p_object_id    in varchar2
   )
   return self as result,
   /**
    * Returns the identifier (name) of the office that owns the location for the published object
    */
   member function office_id
   return varchar2,
   /**
    * Returns the identifier (name) of the location for the published object
    */
   member function location_id
   return varchar2,
   /**
    * Returns the public name for the identifier the object is published as
    */
   member function public_name
   return varchar2,
   /**
    * Returns the numeric key for the base parameter of the published object
    */
   member function base_parameter_code
   return number,
   /**
    * Returns the identifier (name) of the base parameter of the published object
    */
   member function base_parameter_id
   return varchar2,
   /**
    * Returns the type-dependent identifier (name) of the published object
    */
   member function object_type
   return varchar2,
   /**
    * Returns the type of the published object
    */
   member function object_id
   return varchar2
);
/

create or replace public synonym cwms_t_published_id for published_id_t;
