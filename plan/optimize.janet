(use "./rule")

(defn optimize-one [expr]
  (let [optimized (some |($ expr) (or (rules (first expr)) []))]
    (if optimized (optimize-one optimized) expr)))

(defn optimize [expr]
  (let [[op internal & children] expr
        expr [op internal ;(map optimize children)]]
    (optimize-one expr)))
