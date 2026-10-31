(import "./stack")
(import "./svg")

(def s (svg/new))

(svg/transformed s
  [(svg/translated 20 0)]
  (svg/polygon s [[10 10] [10 50] [50 50] [50 10]]))

(pp (:__svg s))
