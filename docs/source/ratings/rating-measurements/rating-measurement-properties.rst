.. _rating-measurement-properties:

Rating Measurement Properties
=============================

Measurement Number
------------------

The **Measurement Number** is a text identifier, up to 36 characters. The location
and measurement number together form the primary key.

Date
----

The **Date** refers to when the measurement was made. This is stored in the database
in UTC.

Stage and Flow
--------------

The measurements for the gage height (stage) and computed discharge (flow). The
stage height and flow are stored in meters and cubic meters per second,
respectively.

Quality
-------

The **Quality** may be one of the following options and are each represented by
a single character in the database.

.. table:: Quality Codes

    +--------------+--------------+--------------------------------------------------+
    | Quality Name | Quality Code | Description                                      |
    +==============+==============+==================================================+
    | Excellent    | E            | Measured flow is within 2% of actual flow        |
    +--------------+--------------+--------------------------------------------------+
    | Good         | G            | Measured flow is within 5% of actual flow        |
    +--------------+--------------+--------------------------------------------------+
    | Fair         | F            | Measured flow is within 8% of actual flow        |
    +--------------+--------------+--------------------------------------------------+
    | Poor         | P            | Measured flow is more than 8% of the actual flow |
    +--------------+--------------+--------------------------------------------------+
    | Unspecified  | U            | Quality is unspecified                           |
    +--------------+--------------+--------------------------------------------------+

For applications such as the Rating Editor in applications such as REGI or CWMSVue,
an Error Margin is rendered. The length of this bar is tied to the Quality set
for the measurement data.

Change in Time (DTime)
----------------------

The change in time is the elapsed measurement time in hours.

Change in Height (DHeight)
--------------------------

This tracks the change in height during the measurement.

Agency
------

The agency who collected the measurement.

Percent Difference
------------------

This is the percent difference between the measurement and the shifted rating.

Party
-----

The party or group of people who collected the measurement.

Rating
------

Shift
-----

Flow Adjust
-----------

Condition
---------

Air Temperature
---------------

The air temperature at the time of measurement.

Water Temperature
-----------------

The water temperature at the time of measurement.

Water Manager's Comments
------------------------

The water manager's comments is a text field allowing up to 256 characters.

Remarks
-------

The remarks is a text field allowing up to 256 characters.

Use Measurements
----------------

This is a boolean that indicates whether the measurement is marked for use.
