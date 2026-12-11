type 'a t = { mutable a : 'a }
type +'a bad = 'a t# box
