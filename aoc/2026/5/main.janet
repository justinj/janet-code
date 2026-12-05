# N.B. The of the `+` arm matters, because if we put the :append case before
# the :swap case, it will match and we will exit the `+` arm of the peg and
# commit to that. So, because this grammar is not prefix-safe we have to put
# the :swap case first (or move the brackets inside of the `+` arm).
(def button-peg
  ~(some
     (*
      "["
      (+
       (/ (* (<- :d) "->" (<- :d)) ,|[:swap (scan-number $0) (scan-number $1)])
       (/ (<- :d) ,|[:append (scan-number $)])
       (/ (* "*" (<- :d)) ,|[:mult (scan-number $)])
       (/ (* "/" (<- :d)) ,|[:div (scan-number $)])
       (/ "oct" [:oct])
       (/ "bksp" [:bksp]))
      "]" :s*)))

(defn to-num [digits]
  (reduce |(+ (* 10 $0) $1) 0 digits))

(defn digs-dec [n]
  (map |(- $ (chr "0")) (string/format "%d" n)))
(defn digs-oct [n]
  (map |(- $ (chr "0")) (string/format "%o" n)))

(defn press [screen button]
  (def new-screen
    (match button
      [:append n] (+ n (* screen 10))
      [:mult n] (* screen n)
      [:div n] (math/floor (/ screen n))
      [:swap from to] (to-num (map |(if (= $ from) to $) (digs-dec screen)))
      [:oct] (to-num (digs-oct screen))
      [:bksp] (math/floor (/ screen 10))
      _ (errorf "bad button %j" button)))
  (if (> new-screen 9999) screen new-screen))

(defn part-1 [buttons]
  (def seen @{})
  (def stack @[[0 0]])
  (loop [[screen presses] :iterate (array/pop stack)]
    (put seen screen true)
    (unless (>= presses 3)
      (each btn buttons
        (array/push stack [(press screen btn) (inc presses)]))))
  (sum (keys seen)))

(defn part-2 [buttons]
  (def seen @{})
  (def stack @[[0 0]])
  (loop [[screen presses] :iterate (array/pop stack)]
    (unless (has-key? seen screen)
      (put seen screen true)
      (each btn buttons
        (array/push stack [(press screen btn) (inc presses)]))))
  (sum (keys seen)))

(def sample-buttons (peg/match button-peg (slurp "sample")))
(def input-buttons (peg/match button-peg (slurp "input")))

(assert (= 4268 (part-1 sample-buttons)))
(assert (= 35332647 (part-2 sample-buttons)))

(assert (= 17661 (part-1 input-buttons)))
(assert (= 42533537 (part-2 input-buttons)))
