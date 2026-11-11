(defn next-int [x]
  (def c (band x (- x)))
  (def r (+ x c))
  (def xor (bxor r x))
  (def shifted (brshift xor 2))
  (bor
    r
    (math/floor (/ (brshift xor 2) c))))

(printf "%d" 2r1001110)
(printf "%d" (next-int 2r1001110))
