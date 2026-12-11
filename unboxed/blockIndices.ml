(* Compiler command:
~/softwares/bin/ocamlopt -I +stdlib_stable stdlib_stable.cmxa blockIndices.ml -o p.exe
*)

(* type t = { mutable x : int [@atomic] }
let i = (.x)

let () = let (t, idx) idx_atomic = i in print_int idx; *)


(* https://oxcaml.org/documentation/unboxed-types/block-indices/ *)


open Stdlib_stable

type pt = { x : int; y : int }
type line = { p : pt#; q : pt# }

(* Creating an immutable block index into a nested record *)
let mk_idx () : (line, int) idx_imm = (.q.#y)

let get_coord (line : line) (i : (line, int) idx_imm) : int =
  (* If [i] is [(.q.#y)], then the below is similar to to [line.q.#y] *)
  Idx_imm.get line i

(* Creating a block index into an array *)
let first_int () : (int array, int) idx_mut =
  Idx_mut.unsafe_create_into_array 0

let inc_coord (pts : 'a) (i : ('a, int) idx_mut) =
  (* Equivalent to [pts.(i) <- pts.(i) + 1] when [i] is in bounds and [pts] is
     an [int array]. But this function could also be used update a mutable
     record containing an [int]. *)
  Idx_mut.set pts i (Idx_mut.get pts i + 1)