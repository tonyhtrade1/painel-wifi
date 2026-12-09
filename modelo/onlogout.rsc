:global icLog
:if ([:typeof $icLog] != "array") do={ :set icLog [:toarray ""] }
:local d [/system clock get date]
:local ms {"jan"="01";"feb"="02";"mar"="03";"apr"="04";"may"="05";"jun"="06";"jul"="07";"aug"="08";"sep"="09";"oct"="10";"nov"="11";"dec"="12"}
:local h ([:pick $d 7 11] . "-" . ($ms->[:pick $d 0 3]) . "-" . [:pick $d 4 6] . "T" . [/system clock get time] . "-03:00")
:if ([:len $icLog] < 2000) do={ :set ($icLog->[:len $icLog]) ("saida|" . $"mac-address" . "|" . $address . "|" . $h) }
