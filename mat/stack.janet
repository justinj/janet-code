(import "./matrix")

(defn new []
  @[matrix/id])

(defn apply-mat [stack mat]
  (array/push
    stack
    (matrix/mul (array/pop stack) mat)))

(defn push [stack]
  (array/push
    stack
    (last stack)))

(defn pop [stack]
  (array/pop stack))

(defn translate [stack x y]
  (apply-mat
    stack
    (matrix/translate x y)))

(defn scale [stack x y]
  (default y x)
  (apply-mat
    stack
    (matrix/scale x y)))

(defn rotate [stack theta]
  (apply-mat
    stack
    (matrix/rotate theta)))

(defn point [stack x y]
  (matrix/transform
    (last stack)
    [x y]))

(defn compose [& mats]
  (reduce matrix/mul matrix/id mats))
