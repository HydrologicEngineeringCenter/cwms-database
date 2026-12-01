.. _rating-shift-data:

Rating Shift Data
=================

Shifts are gage-height adjustments used to account for temporary changes to rating curves,
without having to redefine the rating curve. The USGS has several methods of computing
shift information for discharge measurements made at stage-discharge stations, slope
stations, rate-of-change in stage stations, and velocity index stations.

The methods for applying shift curves includes Individual and Multiple Shift Curves that can
be used for constant shifts, time interpolation of shifts, stage interpolation, and a
combination of time and stage interpolation.

Individual Shift curve application can be used to apply a constant shift or a shift varied by
stage only. A constant shift creates a  shift curve parallel to the base curve. A shift curve
that varies by stage only has shifts at different gage heights, and does not create a shift
curve parallel to the base curve. Multiple Shift curves can be used in applying shifts so
that the shifts are varied either by time only, or by both stage and time.

The interpolation of shifts happens based on the time, stage or a combination of both. This
depends on the number of Shift Curves, whether a constant shift is involved and the dates for
when a shift begins and ends.

Shift Date
----------

The **Shift Date** identifies a set of Shift data and when the shift data takes effect on the
base curve. This date cannot be set before the base rating curve's effective date. The Shift
Date may be created, copied and deleted.

There may be different Shift Dates for a Rating. This is important for time-interpolation and
the combination of stage and time interpolation among multiple Shift Curves for a base rating.

Creation Date
-------------

A **Creation Date** is also assigned for a Shift Date.

How Shift Data is Applied to the Base Curve
-------------------------------------------

To better understand how the Shift data is applied to create a shifted curve from the base curve,
the following example set of shift points that may be normally used to demonstrate how shift data
is applied.

The following table lists the points of the base curve that the shift data will be applied to.

.. table:: Table of Points on the base curve of the rating

   +---+-----------+-------------------+
   |   | Stage, ft | Flow, cfs         |
   +===+===========+===================+
   | 1 |       1.2 |             200.0 |
   +---+-----------+-------------------+
   | 2 |       3.0 |            4760.0 |
   +---+-----------+-------------------+
   | 3 |       4.3 |           10500.0 |
   +---+-----------+-------------------+
   | 4 |      16.5 |           60300.0 |
   +---+-----------+-------------------+
   | 5 |      18.5 |           71400.0 |
   +---+-----------+-------------------+
   | 6 |      36.0 |          218000.0 |
   +---+-----------+-------------------+

In the following table, we have four (4) Shift points to be applied to a base curve.

.. table:: Table of Shift Points for illustrating the application of Shift Data to a Base Curve

   +---+-----------+--------------------+
   |   | Stage, ft | Shift in Stage, ft |
   +===+===========+====================+
   | A |      13.2 |                0.0 |
   +---+-----------+--------------------+
   | B |      14.5 |                1.2 |
   +---+-----------+--------------------+
   | C |      15.9 |                0.6 |
   +---+-----------+--------------------+
   | D |      16.7 |                0.7 |
   +---+-----------+--------------------+

When a Shift Point is applied, the amount of shift is applied to the stage identified in the Stage
column. This is done by adding the value of the Shift in Stage to the Stage. The Shift points will
now be (A) 13.2 ft, (B) 15.7 ft, (C) 16.5 ft, and (D) 17.4 ft. The flow at these new stages will
be computed using the Rating data of the Base Curve.

The values of the Computed Flow at the Shifted Stages are then substituted for the flow at the
original Stages before Shifting. The Shifted Curve's table will contain the Stages and their Computed
Flow at the Shifted Stage values. The Shifted Curve's table will contain the original values of flow
until the Shift is applied at 13.2 ft. The Stages at which shifts are applied will dictate the
adjustment of the values for flow from the point of 13.2 ft. From the point of 17.4 ft, the shift
will be applied constantly until the highest point of the base rating. The following table illustrates
the flow before and after the shift data is applied.

.. table:: Table of values of flow compared before and after shift data has been applied to a rating

   +---+-----------+--------------------------------------------------+
   |   | Stage, ft |                     Flow, cfs                    |
   |   |           +-------------------------+------------------------+
   |   |           | Before Shift is Applied | After Shift is Applied |
   +===+===========+=========================+========================+
   | 1 |       1.2 |                   200.0 |                  200.0 |
   +---+-----------+-------------------------+------------------------+
   | 2 |       3.0 |                  4760.0 |                 4760.0 |
   +---+-----------+-------------------------+------------------------+
   | 3 |       4.3 |                 10500.0 |                10500.0 |
   +---+-----------+-------------------------+------------------------+
   | 4 |  **16.5** |                 60300.0 |            **64046.3** |
   +---+-----------+-------------------------+------------------------+
   | 5 |  **18.5** |                 71400.0 |            **77264.0** |
   +---+-----------+-------------------------+------------------------+
   | 6 |  **36.0** |                218000.0 |           **223864.0** |
   +---+-----------+-------------------------+------------------------+

This can be plotted in a tool such as the Rating Editor, which is available in REGI and CWMSVue. With the
resulting table of values with adjustments to the Flow, the resulting Shifted Curve may be graphically
compared to the base curve.

.. figure:: /media/ratings/shifted-curve-plot.png
    :alt: Resulting Shifted Curve, illustrated in red, and the Base Rating Curve, illustrated in blue.
    :align: center

    Resulting Shifted Curve, illustrated in red, and the Base Rating Curve, illustrated in blue.
