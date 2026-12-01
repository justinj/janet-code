(defn top-k [xs k lt?]
  "Return the k smallest elements in xs according to lt?."
  (def result (array ;(slice xs 0 k)))
  (sort result lt?)
  (each x (slice xs k)
    (when (lt? x (last result))
      (put result (dec (length result)) x)
      (sort result lt?)))
  result)

(defn solve [input lt?]
  (def nums (->> input
                  string/trim
                  (string/split "\n")
                  (map scan-number)))

  (def tally @{})
  (each n nums
    (update tally n |(inc (or $ 0))))

  (def best
    (top-k (pairs tally) 3 |(lt? ($0 1) ($1 1))))

  (* ;(map first best)))

(defn part-1 [input] (solve input >))
(defn part-2 [input] (solve input <))

(def sample (slurp "sample"))
(def input (slurp "input"))

(assert (= (part-1 sample) 186276))
(assert (= (part-2 sample) 193050))
(assert (= (part-1 input) 138371296))
(assert (= (part-2 input) 445611491))
