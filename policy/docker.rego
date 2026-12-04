package main
import rego.v1

final_stage_start := max([i | some i; lower(input[i].Cmd) == "from"])
users := [i | some i; i > final_stage_start; lower(input[i].Cmd) == "user"]
deny contains "La etapa final debe declarar USER" if { count(users) == 0 }
deny contains "El usuario final no puede ser root" if {
  i := max(users)
  u := split(concat(" ", input[i].Value), ":")[0]
  u in {"root", "0"}
}
deny contains "No usar ADD; preferir COPY" if { some c in input; lower(c.Cmd) == "add" }
deny contains "No usar imagen base con etiqueta latest" if {
  some c in input
  lower(c.Cmd) == "from"
  endswith(c.Value[0], ":latest")
}
