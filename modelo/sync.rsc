:local local "{{LOCAL}}"
:local base "{{BASE}}"
:local form "{{FORM}}"
:local fLocal "{{F_LOCAL}}"
:local fViews "{{F_VIEWS}}"
:local fUni "{{F_UNI}}"
:local fCamp "{{F_CAMP}}"
:local fUp "{{F_UP}}"
:local fVer "{{F_VER}}"
:local fCon "{{F_CON}}"
:local fNav "{{F_NAV}}"
:local dir "flash/wifi/"
:local versaoScript "4"
:global icViews
:global icMacs
:global icDia
:global icSlots
:global icPortal
:global icCfg
:if ([:typeof $icViews] != "num") do={ :set icViews 0 }
:if ([:typeof $icMacs] != "array") do={ :set icMacs [:toarray ""] }
:if ([:typeof $icSlots] != "array") do={ :set icSlots {"";"";"";"";"";"";"";"";"";""} }
:if ([:typeof $icPortal] != "str") do={ :set icPortal "" }
:if ([:typeof $icCfg] != "str") do={ :set icCfg "" }
:local d [/system clock get date]
:local hoje 0
:if ([:pick $d 4] = "-") do={
  :set hoje ([:tonum [:pick $d 0 4]] * 10000 + [:tonum [:pick $d 5 7]] * 100 + [:tonum [:pick $d 8 10]])
} else={
  :local meses "janfebmaraprmayjunjulaugsepoctnovdec"
  :local m ([:find $meses [:pick $d 0 3]] / 3 + 1)
  :set hoje ([:tonum [:pick $d 7 11]] * 10000 + $m * 100 + [:tonum [:pick $d 4 6]])
}
:local tm [:tostr [/system clock get time]]
:local hh [:pick $tm 0 2]
:local mm [:pick $tm 3 5]
:if ([:pick $hh 0 1] = "0") do={ :set hh [:pick $hh 1 2] }
:if ([:pick $mm 0 1] = "0") do={ :set mm [:pick $mm 1 2] }
:local agoraHM ([:tonum $hh] * 100 + [:tonum $mm])
:if ($icDia != $hoje) do={ :set icMacs [:toarray ""]; :set icDia $hoje }
:local ok true
:do { /file remove [find name="ic-cfg.txt"] } on-error={}
:do { /tool fetch url=($base . "cfg/" . $local . ".txt") dst-path="ic-cfg.txt" } on-error={ :set ok false }
:local camp ""
:local ver ""
:if ($ok) do={
  :delay 1s
  :local txt [/file get [find name="ic-cfg.txt"] contents]
  :local bruto $txt
  :local min "7"
  :local down ""
  :local up ""
  :local portal "0"
  :local imgs [:toarray ""]
  :while ([:len $txt] > 0) do={
    :local p [:find $txt "\n"]
    :local linha ""
    :if ([:typeof $p] = "nil") do={ :set linha $txt; :set txt "" } else={ :set linha [:pick $txt 0 $p]; :set txt [:pick $txt ($p + 1) [:len $txt]] }
    :if ([:len $linha] > 0) do={ :if ([:pick $linha ([:len $linha] - 1)] = "\r") do={ :set linha [:pick $linha 0 ([:len $linha] - 1)] } }
    :local eq [:find $linha "="]
    :if ([:typeof $eq] != "nil") do={
      :local k [:pick $linha 0 $eq]
      :local v [:pick $linha ($eq + 1) [:len $linha]]
      :if ($k = "v") do={ :set ver $v }
      :if ($k = "min") do={ :set min $v }
      :if ($k = "down") do={ :set down $v }
      :if ($k = "up") do={ :set up $v }
      :if ($k = "portal") do={ :set portal $v }
      :if ($k = "img") do={
        :local a [:find $v ";"]
        :local arq [:pick $v 0 $a]
        :local resto [:pick $v ($a + 1) [:len $v]]
        :local b [:find $resto ";"]
        :local ini [:tonum [:pick $resto 0 $b]]
        :local r2 [:pick $resto ($b + 1) [:len $resto]]
        :local c2 [:find $r2 ";"]
        :local fim 0
        :local naHora true
        :if ([:typeof $c2] = "nil") do={ :set fim [:tonum $r2] } else={
          :set fim [:tonum [:pick $r2 0 $c2]]
          :local r3 [:pick $r2 ($c2 + 1) [:len $r2]]
          :local c3 [:find $r3 ";"]
          :if ([:typeof $c3] != "nil") do={
            :local hi [:tonum [:pick $r3 0 $c3]]
            :local hf [:tonum [:pick $r3 ($c3 + 1) [:len $r3]]]
            :if ($hi < $hf) do={ :set naHora (($agoraHM >= $hi) and ($agoraHM < $hf)) }
            :if ($hi > $hf) do={ :set naHora (($agoraHM >= $hi) or ($agoraHM < $hf)) }
          }
        }
        :if ($naHora and (($ini = 0) or ($hoje >= $ini)) and (($fim = 0) or ($hoje <= $fim)) and ([:len $imgs] < 10)) do={ :set imgs ($imgs, $arq) }
      }
    }
  }
  :if ($bruto != $icCfg or [:len [/file find name=($dir . "cfg.txt")]] = 0) do={
    :do { /tool fetch url=($base . "cfg/" . $local . ".txt") dst-path=($dir . "cfg.txt"); :set icCfg $bruto } on-error={}
  }
  :if ($portal != $icPortal or [:len [/file find name=($dir . "login.html")]] = 0) do={
    :local pok true
    :do { /tool fetch url=($base . "portal/login.html") dst-path=($dir . "login.html") } on-error={ :set pok false }
    :do { /tool fetch url=($base . "portal/alogin.html") dst-path=($dir . "alogin.html") } on-error={ :set pok false }
    :if ($pok) do={ :set icPortal $portal }
  }
  :local rl ""
  :if ([:len $down] > 0 and [:len $up] > 0) do={ :set rl ($up . "/" . $down) }
  :local pid [/ip hotspot user profile find name="anuncio"]
  :if ([/ip hotspot user profile get $pid session-timeout] != [:totime ($min . "m")]) do={ /ip hotspot user profile set $pid session-timeout=($min . "m") }
  :if ([/ip hotspot user profile get $pid rate-limit] != $rl) do={ /ip hotspot user profile set $pid rate-limit=$rl }
  :for i from=0 to=9 do={
    :local alvo ""
    :if ($i < [:len $imgs]) do={ :set alvo [:pick $imgs $i] }
    :local base2 ($dir . "anuncio" . ($i + 1))
    :if ([:len $alvo] > 0) do={
      :local ext [:pick $alvo ([:len $alvo] - 4) [:len $alvo]]
      :local outro ".mp4"
      :if ($ext = ".mp4") do={ :set outro ".jpg" }
      :local caminho ($base2 . $ext)
      :local existe ([:len [/file find name=$caminho]] > 0)
      :if ([:len [/file find name=($base2 . $outro)]] > 0) do={ /file remove [find name=($base2 . $outro)] }
      :local livre [/system resource get free-hdd-space]
      :if ($alvo != [:pick $icSlots $i] or !$existe) do={
        :if ($existe or ($livre > 600000)) do={
          :do { /tool fetch url=($base . "dados/img/" . $alvo) dst-path=$caminho; :set ($icSlots->$i) $alvo } on-error={}
        } else={ :log warning ("wifi-sync: sem espaco para " . $alvo) }
      }
      :set camp ($camp . [:pick $alvo 0 ([:len $alvo] - 4)] . "-")
    } else={
      :if ([:len [/file find name=($base2 . ".jpg")]] > 0) do={ /file remove [find name=($base2 . ".jpg")] }
      :if ([:len [/file find name=($base2 . ".mp4")]] > 0) do={ /file remove [find name=($base2 . ".mp4")] }
      :set ($icSlots->$i) ""
    }
  }
  /file remove [find name="ic-cfg.txt"]
}
:global icRep
:local agora [/system resource get uptime]
:local enviar false
:if ([:typeof $icRep] != "time") do={ :set enviar true } else={ :if ((($agora - $icRep) >= 15m) or ($agora < $icRep)) do={ :set enviar true } }
:if ([:len $form] > 10 and $enviar) do={
  :local tempo [:tostr $agora]
  :local con [/ip hotspot host print count-only]
  :local nav [/ip hotspot active print count-only]
  :local url ($form . "\3F" . $fLocal . "=" . $local . "&" . $fViews . "=" . $icViews . "&" . $fUni . "=" . [:len $icMacs] . "&" . $fCamp . "=" . $camp . "&" . $fUp . "=" . $tempo . "&" . $fVer . "=" . $ver . "&" . $fCon . "=" . $con . "&" . $fNav . "=" . $nav . "&submit=Submit")
  :local enviado $icViews
  :do { /tool fetch url=$url output=none; :set icViews ($icViews - $enviado); :set icRep $agora } on-error={ :log warning "wifi-sync: falha ao enviar relatorio" }
}
