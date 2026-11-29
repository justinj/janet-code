(use "./rule" "./optimize")

(defn make-rel-list [& rels]
  ['rel-list {} ;rels])

(defn make-scan [table-id]
  ['scan table-id])

(defn make-select [input p]
  ['select {} input p])

(defn make-project [input cols]
  ['project {:cols cols} input])

(defn make-map [input cols]
  ['map {:cols cols} input])
