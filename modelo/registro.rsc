:global icLog
:global icWan
:global icWanT
:if ([:typeof $icLog] != "array") do={ :set icLog [:toarray ""] }
:if ([:typeof $icWanT] != "num") do={ :set icWanT 0 }
:set icWanT ($icWanT + 1)
:if (([:typeof $icWan] != "str") or ($icWan = "") or ($icWanT >= 10)) do={
  :set icWanT 0
  :do { :set icWan ([/tool fetch url="https://api.ipify.org" as-value output=user]->"data") } on-error={}
}
:local f "{{FORM}}"
:local n 0
:local falhou false
:local tot [:len $icLog]
:if ($tot > 0) do={ :for i from=0 to=($tot - 1) do={
  :if ((!$falhou) and ($n < 25)) do={
    :local e ($icLog->$i)
    :local a [:find $e "|"]
    :local b [:find $e "|" ($a + 1)]
    :local c [:find $e "|" ($b + 1)]
    :local ev [:pick $e 0 $a]
    :local mc [:pick $e ($a + 1) $b]
    :local ip [:pick $e ($b + 1) $c]
    :local hr [:pick $e ($c + 1) [:len $e]]
    :do {
      /tool fetch url=($f . "?{{E_LOCAL}}={{LOCAL}}&{{E_EVENTO}}=" . $ev . "&{{E_MAC}}=" . $mc . "&{{E_IP}}=" . $ip . "&{{E_WAN}}=" . $icWan . "&{{E_HORA}}=" . $hr) output=none
      :set n ($n + 1)
    } on-error={ :set falhou true }
  }
} }
:if ($n > 0) do={
  :local resto [:toarray ""]
  :local tl [:len $icLog]
  :if ($tl > $n) do={ :for j from=$n to=($tl - 1) do={ :set ($resto->[:len $resto]) ($icLog->$j) } }
  :set icLog $resto
}
