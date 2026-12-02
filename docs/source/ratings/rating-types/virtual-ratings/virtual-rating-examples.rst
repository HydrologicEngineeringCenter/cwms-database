.. _virtual-rating-examples:

Virtual Rating Examples
=======================

Example 1
---------

Consider a virtual rating with one independent parameter - measured stage - and a
dependent parameter of flow with the following source ratings and connections string:

    - R1 is a rating with an independent parameter of measured stage and a dependent
      parameter of stage correction.
    - R2 is a formula which adds its 1st input - measured stage - to its 2nd input -
      stage correction - to generate an output of corrected stage.
    - R3 is a rating with an independent parameter of corrected stage and a dependent
      parameter of flow.
    - The connection string is R2I1=I1,R2I2=R1D,R3I1=R2D

The source rating connection points R1D, R2I1, R2I2, R2D, and R3I1 are all specified in
the connection string, leaving the source rating connection points R1I1 and R3D
unspecified. The last unspecified source rating connection point in order, R3D, becomes
the dependent parameter for the source rating, and R1I1 is connected by default to I1.

.. image:: /media/ratings/virtual-rating-example-1.png
    :alt: Virtual Rating Example 1
    :align: center

Example 2
---------

Consider a virtual rating with independent parameters of index velocity and stage and a
dependent parameter of flow with the following source ratings and connection strings:

    - R1 is a rating with an independent parameter of index speed and a dependent
      parameter of stage correction.
    - R2 is a rating with an independent parameter of stage and a dependent parameter of
      cross-sectional area.
    - R3 is a formula which multiplies its 1st input - average speed - to its 2nd input -
      cross-sectional area - to generate an output of flow.
    - The connection string is R2ID=R3I1,R2D=R3I2

The source rating connection points R1D, R2D, R3I1, and R3I3 are all specified in the
connection string, leaving the source rating connection points R1I1, R2I1, and R3D
unspecified. The last unspecified source rating connection in order, R3D, becomes the
dependent parameter for the source rating, while R1I1 and R2I1 are connected by default
to I1 and I2, respectively.

.. image:: /media/ratings/virtual-rating-example-2.png
    :alt: Virtual Rating Example 2
    :align: center

Example 3
---------

Consider a virtual rating with an independent parameter of reservoir storage and a dependent
parameter of surface with the following source ratings and connection string:

    - R1 is a rating with an independent parameter of reservoir elevation and a dependent
      parameter of storage.
    - R2 is a rating with an independent parameter of reservoir elevation and a dependent
      parameter of surface area.
    - The connection string is R1I1=R2I1

The source rating connection points R1I1 and R2I1 are both specified in the connection string,
leaving the source rating connection points R1D and R2D unspecified. The last unspecified
source rating connection point in order, R2D, becomes the dependent parameter for the source
rating, while R1D is connected by default to I1.

.. image:: /media/ratings/virtual-rating-example-3.png
    :alt: Virtual Rating Example 3
    :align: center
