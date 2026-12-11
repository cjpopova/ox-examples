type 'a aliased = { a : 'a @@ aliased } [@@unboxed]

val cons : 'a @ aliased -> 'a aliased list @ unique -> 'a aliased list @ unique