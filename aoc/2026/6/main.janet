(def sample (slurp "sample"))
(def input (slurp "input"))

(defn parse-input [input]
  (def lines (string/split "\n" (string/trim input)))
  (map
    (fn [line]
      (def [from to] (string/split "-" line))
      (def ts (string/split "," to))
      [(scan-number from)
       (map scan-number ts)])
      lines))

(defn graph [parsed]
  (def tab @{})
  (each [from ns] parsed
    (each n ns
      (update tab from |(array/push (or $ @[]) n))
      (update tab n |(array/push (or $ @[]) from))))
  tab)

(defn corners [parsed]
  "The corners of the grid are those with exactly two neighbours."
  (map
    first
    (filter
      (fn [[_ ns]] (= 2 (length ns)))
      (pairs parsed))))

# Janet has no built-in queue :(
(defn distances [from graph]
  (def queue @[[from 0]])
  (var i 0)
  (def result @{})
  (while (< i (length queue))
    (def [node dist] (queue i))
    (++ i)
    (unless (has-key? result node)
      (put result node dist)
      (each n (graph node)
        (array/push queue [n (inc dist)]))))
  result)

(defn part-1 [input]
  "The center of the grid is the light which is equidistant from every
  corner."
  (def g (graph (parse-input input)))
  (def corner-dists
    (map |(distances $ g) (corners g)))
  (label done
         (each k (keys g)
           (when (= ;(map |($ k) corner-dists))
             (return done k)))))

(assert (= 1352 (part-1 input)))
(assert (= 6 (part-1 sample)))

(defn set-of [xs] (tabseq [x :in xs] x true))

(defn manhattan-circle [[x y] r]
  (def result @[])
  (for i 0 r
    (array/push result
                [(+ x i) (+ y (- r i))]
                [(+ x (- r i)) (- y i)]
                [(- x (- r i)) (+ y i)]
                [(- x i) (- y (- r i))]))
  (set-of result))

(defn intersect-all [circles]
  (def result @[])
  (eachk pt (circles 0)
    (when (all |($ pt) circles)
      (array/push result pt)))
  result)

(defn possible-locations [g desired known]
  (def desired-dists (distances desired g))
  (def known-dists (map |[($0 1) (desired-dists ($0 0))] (pairs known)))
  (def circles (map (fn [[pt r]] (manhattan-circle pt r)) known-dists))
  (intersect-all circles))

(defn try-learn [g desired known]
  (def locs (possible-locations g desired known))
  (if (one? (length locs)) (locs 0) nil))


(defn part-2 [input desired known]
  (def known (merge known))
  (def g (graph (parse-input input)))
  # Try to grow our set of known-verts
  (label
    done
    (while (not (has-key? known desired))
      (for i 1 (inc (length g))
        (unless (has-key? known i)
          # Try to learn to location of i.
          (def locs (possible-locations g i known))
          (when (one? (length locs))
            (put known i (first locs))
            # Now attempt to learn desired.
            ))
        (when-let [target (try-learn g desired known)]
                      (return done target))
      ))))

(assert (= [12 22]
           (part-2 sample 7 {1 [11 20]
                             2 [10 22]
                             3 [12 20]})))

(assert (= [34 55]
           (part-2 input 2026 {1 [47 30]
                               2 [29 59]
                               3 [56 35]})))
