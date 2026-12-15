.. _rating-metadata:

Rating Metadata
===============

Ratings have the following metadata:

Effective Date
--------------

The **effective date** is the date and time used to uniquely identify a rating with the
rating specification. This determines if and when this curve will be used to rate data.

Transition Start Date
---------------------

The **transition start date** is an optional date and time set earlier than a rating's
effective date. This is the date and time at which to start transitioning from the
previous rating to a current rating. If the in-range lookup method of the specification
is LINEAR, the dependent value will be linearly interpolated between the transition
start date and the effective date based on the time of the independent parameter
value(s). If no transition start date is specified, the interpolation is between the
effective dates of the previous rating and this one.

Creation Date
-------------

The **creation date** is the date and time that the rating was first known. This
information is used when performing historical ratings (ratings at a past point in time)
to filter out information that was not known at the time. If not specified in the
external representation, this field is set to the current time when the rating is loaded
into the database. This information is output when ratings are retrieved from the
database to preserve the information.

This is used to enable recreation of rating operations that happened after the effective
date but before the new rating was entered into the database when necessary. This usage
is controlled by the **p_rating_time** parameter in the rating API routines.

Active Flag
-----------

The **active flag** is a boolean that determines if a rating is available for use. If set
to true, the rating is available for use. If false, the rating will not be used in
any rating operation.

Native Units
------------

The **native units** specify the units of the independent and dependent parameters of the
external representation.

Description
-----------

The **description** is descriptive text of the rating, limited to 256 characters.
