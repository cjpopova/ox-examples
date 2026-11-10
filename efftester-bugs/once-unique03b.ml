(* I originally wrote these examples to experiment with @once on values,
and figured @ unique would trgger errors, but it doesn't, so idk what's going on

*)
let okay () = let x : int @ unique = 42 
  in (x, x)


let okay2 () = let x : string @ unique = "hello"
  in (x, x)

(*
let bad () = let f : (int -> int) @ once  = fun y -> y
  in (f, f)
*)

(* from paper: Oxidizing OCaml with Modal Memory Management 
this is supposed to fail?? *)
type ('a, 'b) pair = { fst : 'a; snd : 'b }
let process_parts_wrong (pair @ unique) = 
    let x @ unique = pair.fst in 
    let y @ unique = pair.fst in 
    ()
