(defn stride [xs k]
  "Returns between k and 2k evenly spaced samples from xs."
  (var distance 1)
  (var remaining 1)
  (var end nil)
  (def result @[])
  (each x xs
    (-- remaining)
    (when (zero? remaining)
      (array/push result @{:x x :size distance})
      (set remaining distance))
    (when (>= (length result) (* 2 k))
      (*= distance 2)
      (for i 0 k
        (put result i (result (* 2 i)))
        (put-in result [i :size] distance))
      (array/remove result k (length result)))
    (set end x))
  (when (not (empty? result))
    (put-in result [(dec (length result)) :size] (- distance remaining -1)))
  (array/push result @{:x end :size 0})
  result)

(pp (stride (range 100) 8))
