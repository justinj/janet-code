# An EXPRESSION is a tuple of the form
#
# (OPERATOR INTERNAL & CHILDREN)
(use "./rule" "./scalar" "./optimize")

(defn assert-empty [xs]
  (unless (empty? xs)
    (error "too many args")))

(defn build-scalar [expr]
  (match expr
    ['+ & args] (reduce make-+ (make-num 0) (map build-scalar args))
    ['* & args] (reduce make-* (make-num 1) (map build-scalar args))
    ['- a b & rst]
    (do
      (assert-empty rst)
      (make-- (build-scalar a) (build-scalar b)))
    ['/ a b & rst]
    (do
      (assert-empty rst)
      (make-/ (build-scalar a) (build-scalar b)))
    (cond
      (number? expr) (make-num expr)
      (symbol? expr) (make-var expr))))

(pp (build-scalar ~(+ 1 a 2)))
(pp (optimize (build-scalar ~(+ 1 a 2))))

(pp
  (optimize
    (make-+
      (make-num 1)
      (make-+
        (make-num 4)
        (make-num 5)))))

(pp
  (optimize
    (make-+
      (make-var :v)
      (make--
        (make-num 4)
        (make-num -4)))))
