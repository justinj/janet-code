(def rules @{})

(defn add-rule [op rule]
  (when (not (has-key? rules op))
    (put rules op @[]))
  (array/push (rules op) rule))

(defmacro defrule [pat res]
  ~(add-rule ,(first pat)
             (fn [expr] (match expr ,pat ,res nil))))
