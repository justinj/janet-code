(def input (slurp "input"))
(def sample (slurp "sample"))

(defn solve [input part-2?]
  (def ary
    (->> input
         string/trim
         (string/split "\n")
         (map |(map |(= (chr "#") $) $))))

  (def height (length ary))
  (def width (length (ary 0)))

  (def tree?
    (tabseq [x :range [0 width]
             y :range [0 height]
             :when ((ary y) x)]
      [x y] true))

  (var num-squares 0)
  (loop [[x y] :keys tree?
         :when (tree? [x y])
         dx :range [1 (min (- width x) (- height y))]
         dy :range [0 (if part-2? (- height y) 1)]
         :when (tree? [(+ x dx) (+ y dy)])
         :when (tree? [(+ x dx (- dy)) (+ y dy dx)])
         :when (tree? [(- x dy) (+ y dx)])]
    (++ num-squares))
  num-squares)

(defn part-1 [input] (solve input false))
(assert (= (part-1 input) 427))

(defn part-2 [input] (solve input true))
(assert (= (part-2 input) 2675))
