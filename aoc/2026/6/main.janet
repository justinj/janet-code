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

(defn make-graph [parsed]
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
  (def g (make-graph (parse-input input)))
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

(defn position-of [g desired known]
  "Returns the position of desired in g based on known, or nil if it's
  ambiguous."
  (or (known desired)
      (let [locs (possible-locations g desired known)]
        (when (one? (length locs))
          (put known desired (locs 0))
          (locs 0)))))

(defn part-2 [input desired known]
  # Convert to a table.
  (def known (merge known))
  (def graph (make-graph (parse-input input)))

  (loop [_ :iterate (not (position-of graph desired known))
         # If we don't yet known the location of desired, we must try to
         # learn some other light's location.
         i :range-to [1 (length graph)]
         # We want to loop until we get a new fact. That is, position-of
         # teaches us something that was not immediately in known.
         :unless (has-key? known i)
         :until (position-of graph i known)])
  (position-of graph desired known))

(assert (= [12 22]
           (part-2 sample 7 {1 [11 20]
                             2 [10 22]
                             3 [12 20]})))

(assert (= [34 55]
           (part-2 input 2026 {1 [47 30]
                               2 [29 59]
                               3 [56 35]})))
