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

  (defn at [[x y]]
    (if (or (< x 0) (< y 0) (>= x width) (>= y height))
      false
      ((ary y) x)))

  (var num-squares 0)

  (loop [x :range [0 width]
         y :range [0 height]]
    (when (at [x y])
      (loop [dx :range [1 (- width x)]
             dy :range [0 (if part-2? (- height y) 1)]]
        (let [d [dx dy]]
          (when (and (at [(+ x dx) (+ y dy)])
                     (at [(+ x dx (- dy)) (+ y dy dx)])
                     (at [(- x dy) (+ y dx)]))
            (++ num-squares))))))
  num-squares)

(defn part-1 [input]
  (solve input false))

(assert (= (part-1 input) 427))

(defn part-2 [input]
  (solve input true))

(assert (= (part-2 input) 2675))
