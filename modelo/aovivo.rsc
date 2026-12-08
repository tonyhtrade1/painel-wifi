:local u "{{AOVIVO}}"
:local c [/ip hotspot host print count-only]
:local n [/ip hotspot active print count-only]
:do { /tool fetch url=($u . "\3Fl={{LOCAL}}&k={{CHAVE}}&c=" . $c . "&n=" . $n) output=none } on-error={}
