.. _rating-measurements:

Rating Measurement Data
=======================

To maintain and verify the accuracy of the stage and flow data collected from
stream gages, measurement data must be collected, studied, and verified
periodically. Changes to a stream channel may affect the accuracy of the
established rating for a stream gage location. The measurement data is collected
is used to update, revise, and refine the rating for a stream gage location.
More information regarding measurements and their value to creating and
maintaining a stream gage rating is discussed under :ref:`USGS Stream Measurements
<usgs-stream-measurements>`.

Rating Measurement Properties
-----------------------------

Rating measurement data has the following properties in the CWMS Database.

.. table:: Rating Measurement Properties

    +------------------+--------------------+----------------------------------------------+
    | Property         | Database Column    | Description                                  |
    +==================+====================+==============================================+
    || Measurement     | ``meas_number``    || Text identifier for a measurement, up to    |
    || Number          |                    || 36 characters. The location and measurement |
    ||                 |                    || number together form the primary key.       |
    +------------------+--------------------+----------------------------------------------+
    | Date             | ``date_time``      || When the measurement was made and stored in |
    |                  |                    || UTC.                                        |
    +------------------+--------------------+----------------------------------------------+
    | Stage            | ``gage_height``    || Gage height of the measurement, stored in   |
    |                  |                    || meters.                                     |
    +------------------+--------------------+----------------------------------------------+
    | Flow             | ``flow``           || Computed flow based on the gage height,     |
    |                  |                    || stored in cubic meters per second.          |
    +------------------+--------------------+----------------------------------------------+
    | Quality          | ``quality``        || Quality of the measurement and stored as a  |
    |                  |                    || single character. See quality-codes_ for    |
    |                  |                    || details.                                    |
    +------------------+--------------------+----------------------------------------------+
    || Change in Time  | ``delta_time``     | Elapsed measurement time in hours.           |
    || (DTime)         |                    |                                              |
    +------------------+--------------------+----------------------------------------------+
    || Change in Height| ``delta_height``   | Change in gage height during the measurement.|
    || (DHeight)       |                    |                                              |
    +------------------+--------------------+----------------------------------------------+
    | Agency           | ``agency_code``    | The agency who made the measurement.         |
    +------------------+--------------------+----------------------------------------------+
    || Percent         | ``pct_diff``       || The percent difference between the          |
    || Difference      |                    || measurement and the shifted rating.         |
    +------------------+--------------------+----------------------------------------------+
    | Party            | ``party``          || The party or group of people who made the   |
    |                  |                    || the measurement.                            |
    +------------------+--------------------+----------------------------------------------+
    | Rating           | ``cur_rating_num`` | The current rating used.                     |
    +------------------+--------------------+----------------------------------------------+
    | Shift            | ``shift_used``     | The shift applied.                           |
    +------------------+--------------------+----------------------------------------------+
    | Flow Adjust      | ``flow_adj_id``    | Code for any flow adjustment.                |
    +------------------+--------------------+----------------------------------------------+
    | Condition        | ``ctrl_cond_id``   | Condition of the rating control.             |
    +------------------+--------------------+----------------------------------------------+
    || Air             | ``air_temp``       | Air temperature at the time of measurement.  |
    || Temperature     |                    |                                              |
    +------------------+--------------------+----------------------------------------------+
    || Water           | ``water_temp``     || Water temperature at the time of            |
    || Temperature     |                    || measurement.                                |
    +------------------+--------------------+----------------------------------------------+
    || Water Manager's | ``wm_comments``    || Text field for capturing comments from a    |
    || Comments        |                    || water manager, up to 256 characters.        |
    +------------------+--------------------+----------------------------------------------+
    | Remarks          | ``remarks``        || Text field for capturing remarks, up to 256 |
    |                  |                    || characters.                                 |
    +------------------+--------------------+----------------------------------------------+
    | Use Measurements | ``used``           || Indicates whether the measurement is marked |
    |                  |                    || for use.                                    |
    +------------------+--------------------+----------------------------------------------+

.. _quality-codes::

Quality Codes
-------------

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

For applications such as the **Rating Editor** in applications such as REGI or CWMSVue,
an Error Margin is rendered. The length of this bar is tied to the Quality set
for the measurement data.

.. figure:: /media/ratings/measurements_regi.png
    :alt: Measurement data quality rendered in REGI Rating Editor - Measurements tab
    :align: center

    Measurement data quality rendered in REGI Rating Editor - Measurements tab.
