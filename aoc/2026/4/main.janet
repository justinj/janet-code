(defn periodic? [sig period]
  (label done
    (loop [i :range [0 (length sig)]
           j :range [(+ i period) (length sig) period]]
      (when (and
              (not= (sig i) (chr "?"))
              (not= (sig j) (chr "?"))
              (not= (sig i) (sig j)))
        (return done false)))
    true))

(defn period [sig]
  (label done
    (for i 1 (length sig)
      (when (periodic? sig i)
        (return done i)))
    (length sig)))

(defn part-1 [input]
  (var res 0)
  (def lines
    (->>
      input
      string/trim
      (string/split "\n")))
  (each line lines
    (+= res (period line)))
  res)

(defn part-2 [input]
  (def barcode
    (as-> input _
          (string/trim _)
          (string/split "\n" _)
          (string/join _ "")))
  (period barcode))

(assert (= (part-1 (slurp "sample")) 16))
(assert (= (part-1 (slurp "input")) 8132))
(assert (= (part-2 (slurp "input")) 1642))
