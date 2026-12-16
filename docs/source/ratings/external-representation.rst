.. _external-representation:

External Representation
=======================

The external representation of rating templates, rating specifications, and ratings
that are handled by the CWMS_RATING package for storage and retrieval is an XML
format formally described in the XML schema document
http://www.hec.usace.army.mil/xmlSchema/cwms/Ratings.xsd , which is documented at
http://www.hec.usace.army.mil/xmlSchema/cwms/Ratings.htm . The document root is
"ratings", and may include zero or more "rating-template" elements followed by
zero or more "rating-spec" elements, followed by zero or more "simple-rating",
"usgs-stream-rating", "virtual-rating", and/or "transitional-rating" elements, in
that order.
