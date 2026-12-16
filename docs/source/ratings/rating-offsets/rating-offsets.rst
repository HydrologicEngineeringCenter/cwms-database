.. _rating-offsets:

Rating Offsets
==============

A **Rating Offset** is an optional stage correction used in the logarithmic interpolation
of a USGS-style rating. CWMS subtracts the offset from the stage being rated and from stage
being rated and from both stage values that bound the interpolation interval, then takes
the base-10 logarithm of each adjusted stage.

The offset is expressed in the same units as stage. One offset point defines a constant.
With multiple points, CWMS looks up the offset using the lower of the stage being rated
and the lower endpoint of the interval. If no offset is configured, CWMS uses zero.

Rating Offset Points
--------------------

A rating offset point requires the stage or elevation at which the offset is defined, and
this value must be monotonically increasing. An offset point also requires the offset
amount subtracted from the stage before taking its logarithm.

A rating offset point can also carry an optional note.
