(* This file is related to Ryan Tjoa's "Kinds are Boxing Conventions" submission on addressable kinds *)


(* https://github.com/oxcaml/oxcaml/pull/6712 *)

kind_ k1 = value addressable             (* = value *)
kind_ k2 = bits8 addressable             (* = bits8 addressable *)
kind_ k3 = bits8 addressable addressable (* = bits8 addressable *)

module F(M : sig
  (* Mock out future language features to demonstrate typechecking *)
  type ('a : any) ptr
  val ptr_of : ('a : any addressable). 'a box -> 'a ptr
end) = struct
  open M

  (* Can take a pointer to a [bits8 addressable] in a box *)
  type i8a : bits8 addressable
  let ok1 (i8a : i8a box) = ptr_of i8a

  (* Or a [value] in a box *)
  let ok2 (i8a : string box) = ptr_of i8a

  (* But not to an unaddressable kind, such as [bits8], in a box. We must disallow this because
     [int8# box] is [int8], which is an immediate *)
  (* let bad (i8a : int8# box) = ptr_of i8a *)
  (* Error: The layout of [int8#] is [bits8] but expected a sublayout of
     [any addressable] *)
end

(* From section 3.4 of the paper 
It looks like some of this is still not merged: https://github.com/oxcaml/oxcaml/pull/7756
*)
module Graphix(M : sig
  type pos = { x : int; y : int } 
  type shape = Text of string | Pt | Poly of pos# array 
  (* type graphic' = { mutable pos : pos#; shape : shape# } *)
  type graphic' (* : ((value & value) & (value | empty | value)) box  *)
    = { mutable pos : pos#; shape : shape# }  
  type graphic_compact (* : ((value & value) & (value | empty | value) inherit) box  *)
    = { mutable pos : pos#; inherit shape : shape# }
  end) = struct
    open M
  end
