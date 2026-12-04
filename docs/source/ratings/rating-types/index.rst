.. _ratings-types:

Rating Types
============

Across all the rating types, ratings can have multiple independent parameters
except for USGS Table Ratings. There can only be one dependent parameter.


.. table:: Rating Types

    +---------------+------------------------------------------------------------------+
    | Rating Types  | Characteristics                                                  |
    +===============+==================================================================+
    | Table Rating  || Dependent parameter value is determined by lookup operation(s)  |
    |               || on independent parameter value(s).                              |
    |               || See :ref:`rating-lookup-methods`.                               |
    +---------------+------------------------------------------------------------------+
    || USGS Table   || Table rating of only one independent parameter.                 |
    || Rating       || Log/Log interpolation is used for parameter lookup, and is      |
    ||              || modified by optional linear shifts and logarithmic offsets.     |
    +---------------+------------------------------------------------------------------+
    || Expression   || Dependent parameter value is determined by evaluating           |
    || Rating       || mathematical expression of independent parameter value(s).      |
    +---------------+------------------------------------------------------------------+
    || Virtual      || Rating comprised of multiple source ratings with connections    |
    || Rating       || between source rating parameters.                               |
    +---------------+------------------------------------------------------------------+
    || Transitional || Rating that compares independent parameter values against       |
    || Rating       || selection criteria and evaluate a formula associated with the   |
    ||              || selected case to determine the dependent parameter value.       |
    +---------------+------------------------------------------------------------------+

.. toctree::
    :maxdepth: 1
    :includehidden:

    Table Ratings <table-rating-type>
    USGS Table Ratings <usgs-rating-type>
    Expression Ratings <expression-ratings/expression-rating-type>
    Virtual Ratings <virtual-ratings/virtual-rating-type>
    Transitional Ratings <transitional-ratings/transitional-rating-type>

