(use "./rule" "./optimize")

(def scalar-proto
  @{:type (fn [self expr]
            (match expr
              ['+] :int
              ['-] :int
              ['*] :int
              ['/] :int
              ['num] :int))})

(defn scalar [props]
  (merge {:scalar-props @{}} props))

(defn make-num [num]
  ['num (scalar {:num num})])

(defn make-var [v]
  ['var (scalar {:var v})])

(defn make-scalar-list [& scls]
  ['rel-list (scalar {}) ;scls])

# ints

(defn make-+ [lhs rhs]
  ['+ (scalar {}) lhs rhs])

(defn make-- [lhs rhs]
  ['- (scalar {}) lhs rhs])

(defn make-* [lhs rhs]
  ['* (scalar {}) lhs rhs])

(defn make-/ [lhs rhs]
  ['/ (scalar {}) lhs rhs])

(defrule
  ['+ _ ['num {:num x}] ['num {:num y}]]
  (make-num (+ x y)))
(defrule ['+ _ x ['num {:num 0}]] x)
(defrule ['+ _ ['num {:num 0}] x] x)

(defrule
  ['- _ ['num {:num x}] ['num {:num y}]]
  (make-num (- x y)))
(defrule ['- _ x ['num {:num 0}]] x)

(defrule
  ['* _ ['num {:num x}] ['num {:num y}]]
  (make-num (* x y)))
(defrule ['* _ x ['num {:num 0}]] (make-num 0))
(defrule ['* _ ['num {:num 0}] x] (make-num 0))
(defrule ['* _ ['num {:num 1}] x] x)
(defrule ['* _ x ['num {:num 1}]] x)

(defrule
  ['/ _ ['num {:num x}] ['num {:num y}]]
  (make-num (/ x y)))
(defrule ['/ _ ['num {:num 0}] x] (make-num 0))
(defrule ['/ _ x ['num {:num 1}]] x)

# Commutation
(defrule ['+ _ lhs ['var {:var v}]]
  (unless (= 'var (first lhs))
    (make-+ (make-var v) lhs)))

(defrule ['+ _ ['+ _ ['var {:var v}] a] b]
  (make-+ (make-var v)
          (optimize-one
            (make-+ a b))))

# bools

