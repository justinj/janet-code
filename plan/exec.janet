(def const-proto
  @{:next (fn [self]
            (if (>= (self :i) (length (self :data)))
              nil
              (let [i (self :i)]
                (update self :i inc)
                ((self :data) i))))
    :start (fn [self])})

(defn oconst [data]
  (table/setproto
    @{:data data :i 0}
    const-proto))

(def distinct-proto
  @{:next (fn [self]
            (var result false)
            (while (false? result)
              (let [next-val (:next (self :input))]
                (cond
                  (nil? next-val) (set result nil)
                  (not ((self :table) next-val))
                  (do
                    (set result next-val)
                    (put (self :table) next-val true)))))
            result)
    :start (fn [self])})

(defn odistinct [input]
  (table/setproto
    @{:input input
      :table @{}}
    distinct-proto))

(defn spool [op]
  (let [out @[]]
    (var v (:next op))
    (while (not (nil? v))
      (array/push out v)
      (set v (:next op)))
    out))


(pp (spool (odistinct (oconst [[1 2] [3 4] [1 2]]))))
