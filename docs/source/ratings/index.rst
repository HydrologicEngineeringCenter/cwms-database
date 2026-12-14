.. _ratings:

What is a Rating?
=================

A **rating** is a mathematical relationship between one or several independent parameter(s)
and a dependent parameter. Depending on the location where a rating is used, the independent
parameter(s) used for a rating may be a height such as stage or elevation and additional
parameters such as the measurement of a gate's opening. The dependent parameter's values
result from the values defined for its related independent parameter(s). Whichever set of
independent and dependent parameters are used, a rating is a valuable tool in the processing
of surface water data for water management purposes.

For hydrologic systems, ratings are available for different locations and measured at
different times. Different locations experience changes to their physical characteristics,
especially for streams. For accuracy, stream gages' measurements are checked every 6 - 8 weeks
or more often when and where necessary. For reservoirs however, the rating for its elevation
and area may be updated every 10 years. There are also different types of ratings including
USGS Stream Ratings, which are discussed in :ref:`USGS Stream Ratings <usgs-stream-ratings>`.

.. note::
    As of CWMS version 2.1, the CWMS Oracle database supports the
    storage, retrieval, cataloging and deleting of ratings
    via an application programming interface (API) specified in the
    CWMS_RATING package. In addition, the API also provides numerous
    routines to apply ratings. Several views also exist to allow users
    and developers to easily see the stored ratings. CWMS ratings have
    one or more independent (input) parameters and a single output
    (dependent) parameter. Currently the code allows up to nine
    independent parameters while the views will display up to five
    independent parameters. CWMS 3.1 adds support for new types of
    ratings which are constructed from the rating types included in CWMS
    2.1.

.. toctree::
    :maxdepth: 1

    Rating Curves <rating-details/rating-curves-points>
    Rating Templates <rating-templates/index>
    Rating Specifications <rating-specifications/index>
    Rating Types <rating-types/index>
    Rating Shift Data <rating-shifts/rating-shift-data>
    Rating Measurements <rating-measurements/rating-measurements>
    Rating Extensions <rating-extensions/rating-extensions>
    Rating Offsets <rating-offsets/rating-offsets>
    USGS Stream Ratings <usgs-stream-ratings/usgs-stream-ratings>
    External Representation <external-representation>
    API <cwms-db-ratings-api>
    CWMS Ratings Database Tables <cwms-ratings-database-tables>
