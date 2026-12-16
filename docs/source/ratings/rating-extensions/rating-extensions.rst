.. _rating-extensions:

Rating Extensions
=================

A USGS-style stream rating may include a separately-specified lookup table of stage/discharge
values called a **rating extension**. A rating extension specifies rating points (extension
points) outside the base stage/discharge lookup table and is used to provide historic high
(normally) or low stage/discharge values. When a rating with an extension is applied, the base
lookup table is first extended above and/or below its specified range by including the
appropriate extension points. Any extension points that are within the range of the base
rating table are ignored.

Rating Extension Points
-----------------------

Rating extension points are used to allow a rating curve to look up values beyond the extents
of the curve. Extensions are established on a given rating curve and are copied forward to any
new curves that are subsequently added. This behavior effectively establishes extensions on the
rating specification. Extensions exist in the same space as the rating curve, but the rate
function will ignore extensions in areas that overlap.

A rating extension point is configured for a parent rating with a stage and flow value. The
rating XML can also store an option note up to 16 characters.

Visualizing Rating Extensions
-----------------------------

This can be visualized in the Rating Editor - Extensions tab, which is available in applications
such as REGI or CWMSVue.

Overlapped or ignored values are represented in the Extensions tab by an alternative color in
the table. The overlap between the rating curve and the extension curve can be shown by toggling
the state of the "Only Plot Extension Points" checkbox. When active, the rating curve is rendered
without points and the extension curve is rendered with points.

.. figure:: /media/ratings/rating-extensions-only.png
    :alt: Only Plot Extensions Points
    :align: center

    Plotting only extension points in the REGI Rating Editor - Extensions tab.

When inactive, the realization of the base curve with the extension curve is shown in the plot.

.. figure:: /media/ratings/rating-extensions-inactive.png
    :alt: Only Plot Extension Points Inactive
    :align: center

    Plotting the rating curves along with the extension points in the REGI Rating Editor - Extensions tab.
