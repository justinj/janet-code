(defn embed [s]
  "Embed the string s into [0, 1)."
  (var result 0)
  (eachp [i ch] s
    (+= result (* ch (math/pow 256 (- (inc i)))))
    result)
  result)

(pp (embed "hello"))
(pp (embed "banana"))
(pp (embed "bananaz"))
