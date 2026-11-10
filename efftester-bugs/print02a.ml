
(* let (my_print_bytes : bytes -> unit) = print_bytes *) (* ERR: bytes are heap-allocated like strings, so this is the same issue *)
let (my_print : int -> unit) = print_int (* Naturally not an issue because ints are not heap-allocated *)
(* Another thing that is unclear to me is where print_string gets the @ local annotation; was this inferred? *)
let (my_i_of_s : string -> int) = int_of_string  (* not sure why this isn't problematic? surely since they both end up being external calls *)

(* we can also find the  error via matching that enforces the type constraint*)
(* let () = match print_string with
  | (f : string -> unit) -> ()

let () = match Some(print_string) with
  | Some (f : string -> unit) -> ()
  | _ -> () 

let () = 
    let x = print_string in
    match x with
    | (f : string -> unit) -> ()
*)

(* However, can't find it with higher order functions *)
let ho_arg (f : string -> unit) = f "h";;
ho_arg print_string

let () = (* passing a (string @ global) -> unit function into ho_arg *)
  let str_ref = ref "hi" in
  ho_arg (fun s -> str_ref := "hello")

let ho_ret () : (string -> unit) = print_string

(* what about tuples? yes, we can find the error this way *)
type tup_t = (string -> unit) * unit
(* let tup : tup_t = (print_string, ()) *)


(* NEXT STEPS:
i am thinking that we find another example where the callee is typed at the "new" mode at the top of the lattice
and that if we try to pattern match it with the low "default" point on the lattice and get an error, then this is more reproducible

https://oxcaml.org/documentation/modes/intro/

This example is on the visibility axis which is a PAST mode; unlike localility which is future
I think if foo RETURNED an @read value then typing it as read_write would be a problem
  But the opposite problem I dont understand
*)

(* type t = { fld : int }   
let () =
  let foo (x : t @ read) = x.fld in
  let bar : t -> int = foo in
  match foo with 
  | (f : t -> int) -> () *)
  (* This pattern matches values of type t -> int
       but a pattern was expected which matches values of type
         t @ read -> int *)

(* Okay, this is the same behavior as print_string *)
let () = 
  let consume_local (x : string @ local) : bool = 
    String.length x > 10 
  in
  let consume_local2 : string -> bool = consume_local in
  (* let (consume_local3 : string -> bool) = consume_local in *) 
  (* Error: The value consume_local has type string @ local -> bool 
  but an expression was expected of type string -> bool*)
  ()

  (* Let's try this again with the LINEARITY (future) mode
This one is enforcing the err without the parens
And also reporting different expected types in the = statement vs the match statement
*)
let () =
  let  head_or_empty (l : 'a list @ once) : 'a list =
    match l with
    | _ -> []
    (* | x :: xs -> [x] *) (* including this clause (changing the first clause to match []) causes the return type to be moded @ once *)
  in

  let head_or_empty2 : 'a list -> 'a list = head_or_empty in
  (* The value head_or_empty has type 'a list @ once -> 'a list @ once
       but an expression was expected of type 'a list @ once -> 'a list *)

  let head_or_empty3 : ('a list -> 'a list) = head_or_empty in
  (* Error: The value head_or_empty has type 'a list @ once -> 'a list @ once
       but an expression was expected of type 'a list @ once -> 'a list *)

  match head_or_empty with 
  | (my_map : 'a list -> 'a list) -> ()
  (* Error: This pattern matches values of type 'a list -> 'a list
       but a pattern was expected which matches values of type
         'a0 list @ once -> 'a0 list @ once *)
