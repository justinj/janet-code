# Volcano model. operators `:next` return nil if there is no more.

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
    :start (fn [self] (:start (self :input)))})

(defn odistinct [input]
  (table/setproto
    @{:input input
      :table @{}}
    distinct-proto))

(def none @[])

(defn extract-key [row cols]
  (apply tuple (map row cols)))

(def join-proto
  @{:next
    (fn [self]
      (def {:build build
          :probe probe
          :probe-cols probe-cols
          :tab tab
          :buffer buf} self)

        (label done
          (while (>= (self :buffer-idx) (length buf))
            (put self :buffer-idx 0)
            (array/clear buf)
            (if-let [row (:next probe)]
              (do
                (def key (extract-key row probe-cols))
                (def matches (get tab key none))
                (array/concat buf (map |[;row ;$] matches)))
              (return done nil)))

          (update self :buffer-idx inc)
          (buf (dec (self :buffer-idx)))))
    :start
    (fn [{:build build
          :probe probe
          :build-cols build-cols
          :tab tab}]
      (:start build)
      (:start probe)
      (loop [row :iterate (:next build)]
        (def key (extract-key row build-cols))
        (update tab key |(array/push (or $ @[]) row))))})

(defn ojoin [build build-cols probe probe-cols]
  (table/setproto
    @{:build build :build-cols build-cols
      :probe probe :probe-cols probe-cols
      :tab @{}
      # Rows that are to be emitted.
      :buffer @[]
      :buffer-idx 0}
    join-proto))

(def select-proto
  @{:start (fn [self]
             (:start (self :input)))
    :next (fn [self]
            (label done
            (loop [row :iterate (:next (self :input))]
              (when ((self :p) row) (return done row)))))
                   })

(defn oselect [p input]
  (table/setproto
    @{:input input :p p}
    select-proto))

(defn spool [op]
  (:start op)
  (let [out @[]]
    (var v (:next op))
    (while (not (nil? v))
      (array/push out v)
      (set v (:next op)))
    out))

(pp
  (spool
    (oselect
      (fn [row] (= (row 0) 3))
      (ojoin
        (odistinct
          (oconst
            [[1 10] [3 30] [1 11]]))
        [0]
        (odistinct
          (oconst
            [[1 100] [3 300] [1 101]]))
        [0]))))
