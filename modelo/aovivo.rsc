:local u "{{AOVIVO}}"
:local c [/ip hotspot host print count-only]
:local n [/ip hotspot active print count-only]
:do { /tool fetch url=($u . "\3Fl={{LOCAL}}&k={{CHAVE}}&con=" . $c . "&nav=" . $n) output=none } on-error={}
