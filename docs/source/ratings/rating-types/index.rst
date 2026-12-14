.. _ratings-types:

Rating Types
============

Across all the rating types, ratings can have multiple independent parameters
except for USGS Table Ratings. There can only be one dependent parameter.


.. table:: Rating Types

    +----------------------------+----------------------------------------------------------------+
    | Rating Types               | Characteristics                                                |
    +============================+================================================================+
    | :ref:`table-rating-type`   || Dependent parameter value is determined by lookup operation(s)|
    |                            || on independent parameter value(s).                            |
    |                            || See :ref:`rating-lookup-methods`.                             |
    +----------------------------+----------------------------------------------------------------+
    | :ref:`usgs-rating-type`    || Table rating of only one independent parameter.               |
    |                            || Log/Log interpolation is used for parameter lookup, and is    |
    |                            || modified by optional linear shifts and logarithmic offsets.   |
    +----------------------------+----------------------------------------------------------------+
    | :ref:`expression-ratings`  || Dependent parameter value is determined by evaluating         |
    |                            || mathematical expression of independent parameter value(s).    |
    +----------------------------+----------------------------------------------------------------+
    | :ref:`virtual-rating-type` || Rating comprised of multiple source ratings with connections  |
    |                            || between source rating parameters.                             |
    +----------------------------+----------------------------------------------------------------+
    | :ref:`transitional-ratings`|| Rating that compares independent parameter values against     |
    |                            || selection criteria and evaluate a formula associated with the |
    |                            || selected case to determine the dependent parameter value.     |
    +----------------------------+----------------------------------------------------------------+

.. toctree::
    :maxdepth: 1
    :includehidden:

    Table Ratings <table-rating-type>
    USGS Table Ratings <usgs-rating-type>
    Expression Ratings <expression-ratings/expression-rating-type>
    Virtual Ratings <virtual-ratings/virtual-rating-type>
    Transitional Ratings <transitional-ratings/transitional-rating-type>

