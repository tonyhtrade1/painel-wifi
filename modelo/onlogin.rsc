:global icViews
:global icMacs
:if ([:typeof $icViews] != "num") do={ :set icViews 0 }
:set icViews ($icViews + 1)
:if ([:typeof $icMacs] != "array") do={ :set icMacs [:toarray ""] }
:set ($icMacs->$"mac-address") 1
