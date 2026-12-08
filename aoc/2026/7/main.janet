(def peg
  ~(some
     (*
       (+
         (/ (* (<- :w+) " is at " (<- :d+) "," (<- :d+))
            ,(fn [pt x y] {:pt pt :kind :abs :x (scan-number x) :y (scan-number y)}))
         (/ (* (<- :w+) " is " (<- (* (+ "-" "+") :d+)) "," (<- (* (+ "-" "+") :d+))
               " from " (<- :w+))
            ,(fn [pt dx dy from]
               {:pt pt :kind :rel :from from :dx (scan-number dx) :dy (scan-number dy)}))
         (/ (* (<- :w+) " is between " (<- :w+) " and " (<- :w+))
            ,(fn [pt a b]
               {:pt pt :kind :between :a a :b b})))
       "\n")))

(def sample (slurp "input"))

(def parsed (peg/match peg sample))

(def facts @[])

(each line parsed
  (array/push
    facts
    (match line
      {:pt k :kind :abs :x x :y y}
      [{k 1} [x y]]
      {:pt k :kind :rel :dx dx :dy dy :from from}
      [{k 1 from -1} [dx dy]]
      {:pt k :kind :between :a a :b b}
      [{k -2 a 1 b 1} [0 0]])))

(defn vec+ [a b]
  (def result (merge a))
  (eachp [v c] b
    (update result v |(+ (or $ 0) c))
    (when (zero? (result v)) (put result v nil)))
  result)

(defn vec* [s a]
  (tabseq [[v c] :pairs a] v (* s c)))

(def key< <)
(defn row< [[a _] [b _]]
  (cond
    (has-key? a "X") false
    (has-key? b "X") true
    (key<
      (first (sorted (keys a) key<))
      (first (sorted (keys b) key<)))))

(defn step [mat]
  (sort mat row<)
  (def [pivot [x y]] (first mat))
  (def piv-col (first (sorted (keys pivot) key<)))
  (def [x y] [(* x (/ 1 (pivot piv-col)))
              (* y (/ 1 (pivot piv-col)))])
  (def pivot (vec* (/ 1 (pivot piv-col)) pivot))
  (pp [pivot x y])
  (array/remove mat 0)
  (for i 0 (length mat)
    (def c (or (((mat i) 0) piv-col) 0))
    (def scaled (vec* (- c) pivot))
    (def [vx vy] ((mat i) 1))
    (def sx (* (- c) x))
    (def sy (* (- c) y))
    (put mat i [(vec+ ((mat i) 0) scaled)
                [(+ sx vx) (+ sy vy)]])))

(while (> (length facts) 1)
  (step facts)
  (pp facts))

# (def new-facts @[])
#
# (each fact facts
#   (match fact
#     {:pt pt :kind :rel :dx dx :dy dy :from from}
#     (array/push new-facts
#                 {:pt from :kind :rel :dx (- dx) :dy (- dy) :from pt})
#     {:pt pt :kind :between :a a :b b}
#     (array/push new-facts
#                 {:pt b :kind :extrap :a a :b pt}
#                 {:pt a :kind :extrap :a b :b pt})))
#
# (array/concat facts new-facts)
#
# (array/clear new-facts)
#
# (each f1 facts
#   (each f2 facts
#     (match [f1 f2]
#       [{:pt mid :kind :between :a a1 :b b1}
#        {:kind :rel :pt start :from end :dx dx :dy dy}]
#       (cond
#         (and (= a1 start) (= end mid))
#         (array/push new-facts {:kind :rel :pt mid :from b1 :dx dx :dy dy})
#         (and (= b1 start) (= end mid))
#         (array/push new-facts {:kind :rel :pt mid :from a1 :dx dx :dy dy})
#         (and (= a1 start) (= b1 end))
#         (array/push new-facts
#                     {:kind :rel
#                      :pt mid
#                      :from a1
#                      :dx (/ dx 2)
#                      :dy (/ dy 2)}))
#       [{:pt pt1 :kind :between :a a1 :b b1}
#        {:pt pt2 :kind :between :a a2 :b b2}]
#       (cond
#         (and (= pt1 pt2) (= a1 a2) (not= b1 b2))
#         (array/push new-facts
#                     {:pt b1 :kind :rel :dx 0 :dy 0 :from b2}
#                     {:pt b2 :kind :rel :dx 0 :dy 0 :from b1})
#         (and (= pt1 pt2) (not= a1 a2) (= b1 b2))
#         (array/push new-facts
#                     {:pt a1 :kind :rel :dx 0 :dy 0 :from a2}
#                     {:pt a2 :kind :rel :dx 0 :dy 0 :from a1})
#         (and (not= pt1 pt2) (= a1 a2) (= b1 b2))
#         (array/push new-facts
#                     {:pt pt1 :kind :rel :dx 0 :dy 0 :from pt2}
#                     {:pt pt2 :kind :rel :dx 0 :dy 0 :from pt1})))))
#
# (pp new-facts)
# (array/concat facts new-facts)
# #
# # (def posns (tabseq [[pt posn] :in facts] pt posn))
# #
# # (def posns @{})
# # (each [pt posn] facts
# #   (update posns pt |(array/push (or $ @[]) posn))
# #   (match posn
# #     {:kind :rel :dx dx :dy dy :from from}
# #     (update posns from |(array/push (or $ @[])
# #                                     {:kind :rel :dx (- dx) :dy (- dy) :from pt}))
# #     {:kind :between :a a :b b}
# #     (do
# #       (update posns b |(array/push
# #                          (or $ @[])
# #                          {:kind :extrap :a a :b pt}))
# #       (update posns a |(array/push
# #                          (or $ @[])
# #                          {:kind :extrap :a b :b pt})))))
#
# (def known-posns @{})
#
# (while (not (has-key? known-posns "SHOVEL"))
#   (each fact facts
#     (match fact
#       {:pt k :kind :abs :x x :y y} (put known-posns k [x y])
#       {:pt k :kind :rel :dx dx :dy dy :from from}
#       (when-let [[x y] (known-posns from)]
#         (put known-posns k [(+ x dx) (+ y dy)]))
#       {:pt k :kind :between :a a :b b}
#       (when-let [[ax ay] (known-posns a)
#                  [bx by] (known-posns b)]
#         (put known-posns k [(/ (+ ax bx) 2) (/ (+ ay by) 2)]))
#       {:pt k :kind :extrap :a a :b b}
#       (when-let [[ax ay] (known-posns a)
#                  [bx by] (known-posns b)]
#         (put known-posns k
#              [(+ ax (* 2 (- bx ax)))
#               (+ ay (* 2 (- by ay)))])))))
#
#
# (pp (length known-posns))
# (pp (known-posns "SHOVEL"))
#
# # (pp (find "X"))
# # (assert (= [19385 14297] (find "SHOVEL")))
#
# # (pp posns)
# # (eachk pt posns
# #   (pp pt)
# #   (pp (find pt)))
#
# # A is at 10606,13707
# # B is +17,-161 from A
# # C is -91,+60 from D
# # E is at 10379,13888
# # G is +0,-0 from H
# # SHOVEL is between F and C
# # F is at 9960,13817
# # D is between E and B
#

