(def input (slurp "input"))

(def positions
  {(chr "r") 0
   (chr "o") 1
   (chr "y") 2
   (chr "g") 3
   (chr "b") 4
   (chr "v") 5})

(defn step-length [from to]
  (let [from-pos (positions from)
        to-pos (positions to)
        delta (- to-pos from-pos)]
    (if (pos? delta)
      delta
      (+ 6 delta))))

(defn part-1 [input]
  (let [input (string/trim input)]
    (var dist 0)
    (var state (chr "r"))
    (each ch input
      (+= dist (step-length state ch))
      (set state ch))
    dist))

(assert (= (part-1 input) 3665))

(defn part-2 [input]
  (def counts @{})
  (each ch input
    (update counts ch |(inc (or $ 0))))
  (var dist (* (or (counts (chr "r"))) 6))
  (var state (chr "r"))
  (each ch "vbgyo"
    (+= dist (* (dec (or (counts ch) 1)) 6))
    (when (has-key? counts ch)
      (+= dist (step-length state ch))
      (set state ch)))
  dist)

(assert (= (part-2 "vrvbvg") 33))
(assert (= (part-2 "groovyyoyo") 55))
(assert (= (part-2 "roygbvroygbvroygbv") 103))
(pp (part-2 input))
