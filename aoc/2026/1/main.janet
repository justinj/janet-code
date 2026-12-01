(defn solve [input sorter]
  (def nums (->> input
                  string/trim
                  (string/split "\n")
                  (map scan-number)))

  (def tally @{})
  (each n nums
    (update tally n |(inc (or $ 0))))

  (def counts (pairs tally))
  (sort counts |(sorter ($0 1) ($1 1)))
  (apply * (map first (slice counts 0 3))))

(defn part-1 [input] (solve input >))
(defn part-2 [input] (solve input <))

(def sample (slurp "sample"))
(def input (slurp "input"))

(assert (= (part-1 sample) 186276))
(assert (= (part-2 sample) 193050))
(assert (= (part-1 input) 138371296))
(assert (= (part-2 input) 445611491))
