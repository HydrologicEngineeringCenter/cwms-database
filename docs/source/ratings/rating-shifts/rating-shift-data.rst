.. _rating-shift-data:

Rating Shift Data
=================

**Shifts** are gage-height adjustments used to account for temporary changes to rating
curves, without having to redefine the rating curve. The USGS has several methods of
computing shift information for discharge measurements made at stage-discharge stations,
slope stations, rate-of-change in stage stations, and velocity index stations.

The methods for applying shift curves includes Individual and Multiple Shift Curves that
can be used for constant shifts, time interpolation of shifts, stage interpolation, and a
combination of time and stage interpolation.

Individual Shift curve application can be used to apply a constant shift or a shift
varied by stage only. A constant shift creates a  shift curve parallel to the base curve.
A shift curve that varies by stage only has shifts at different gage heights, and does
not create a shift curve parallel to the base curve. Multiple Shift curves can be used in
applying shifts so that the shifts are varied either by time only, or by both stage and time.

The interpolation of shifts happens based on the time, stage or a combination of both.
This depends on the number of Shift Curves, whether a constant shift is involved and the
dates for when a shift begins and ends.

Shift Date
----------

The **Shift Date** identifies a set of Shift data and when the shift data takes effect on
the base curve. This date cannot be set before the base rating curve's effective date. The
Shift Date may be created, copied and deleted.

There may be different shift dates for a rating. This is important for time-interpolation
and the combination of stage and time interpolation among multiple shift curves for a base
rating.

Creation Date
-------------

A **Creation Date** is also assigned for a shift date.

.. toctree::
    :maxdepth: 1

    How Shift Data is Applied to the Base Curve <rating-shift-application>