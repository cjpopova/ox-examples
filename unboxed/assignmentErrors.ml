(* https://github.com/oxcaml/oxcaml/pull/8124/changes/4e2b61c1ea572ca29d350a5553eebd7da3890b8e
*)

type mut = { mutable a : int; }
let cannot_set (x : mut#) = x.a <- 1
