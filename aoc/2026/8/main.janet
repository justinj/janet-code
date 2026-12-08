(defn find-block [i a]
  (let [n (math/floor (/ (+ 1 (math/sqrt (+ 1 (* 8 i) (* -8 a)))) 2))
        block-start (+ a (/ (* n (- n 1)) 2))
        k (- i block-start)]
    [n k]))

(defn f [seed i]
  (if (< i (length seed)) (seed i)
    (let [[n k] (find-block i (length seed))]
      (f seed (- (* 2 (dec n)) k)))))


(defn solve [at l]
  (for i (dec at) (+ (dec at) l)
    (prin (string/format "%c" (f "cdnbhrvq" i)))))

(solve (+ 100000000000000 1290) 16)
