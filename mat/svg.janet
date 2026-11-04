(import "./matrix")
(import "./stack")

(defn- write-xml [m]
  (prin "<")
  (prin (string (m :tag)) " ")
  (each [key val] (m :properties)
    (prin (string/format "%s=%q " key (string val))))
  (when-let [stroke (m :stroke)]
    (prin (string/format "stroke=%q " (string stroke))))
  (when-let [fill (m :fill)]
    (prin (string/format "fill=%q " (string fill))))
  (print "/>"))

(defn- write-form [form]
  (match form
    {:kind :line
     :from [x1 y1] :to [x2 y2]}
    (write-xml
      {:tag :line
       :properties [[:x1 x1] [:y1 y1] [:x2 x2] [:y2 y2]]
       :stroke (form :stroke)})
    {:kind :polygon
     :points points}
    (write-xml
      {:tag :polygon
       :properties
       [[:points
         (string/join
           (map |(string/format "%f,%f" ($ 0) ($ 1))
                points)
           " ")]]
       :stroke (form :stroke)
       :fill (form :fill)})))

(defn- print-image [svg]
  (let [{:width width
         :height height}
        svg]
    (print
      (string/format "<svg width=\"%d\" height=\"%d\" xmlns=\"http://www.w3.org/2000/svg\">" width height))
    (eachk layer (svg :layers)
      (each form ((svg :layers) layer)
        (write-form form)))
    (print (string/format "</svg>" width height))))

(def- default-stroke :black)
(def- default-fill :none)

(defn- image-to-string [svg]
  (def buf @"")
  (with-dyns [:out buf]
    (print-image svg))
  buf)

(def- svg-proto @{:__svg image-to-string})

(defn new
  "Construct a new, empty svg."
  [&named width height]
  (default width 400)
  (default height 400)
  (table/setproto
    @{:current-layer :default
      :layers {:default @[]}
      :width width
      :height height
      :stack (stack/new)}
    svg-proto))

(defn push-form [svg form]
  (array/push
    ((svg :layers) (svg :current-layer))
    form))

(defn line [svg [x1 y1] [x2 y2] &named stroke]
  (default stroke default-stroke)
  (let [a (stack/point (svg :stack) x1 y1)
        b (stack/point (svg :stack) x2 y2)]
    (push-form svg
      {:kind :line
       :from a :to b
       :stroke stroke}))
  svg)

(defn polygon [svg points &named stroke fill]
  (default stroke default-stroke)
  (default fill default-fill)

  (def points
    (map |(stack/point (svg :stack) ($ 0) ($ 1)) points))
  (push-form svg
    {:kind :polygon
     :points points
     :stroke stroke
     :fill fill})
  svg)

(defn rect [svg x y w h &named stroke fill]
  (let [x1 x
        y1 y
        x2 (+ x w)
        y2 (+ y h)]
    (polygon svg [[x1 y1] [x2 y1] [x2 y2] [x1 y2]]
             :stroke stroke
             :fill fill)))

(defn push [svg]
  (stack/push (svg :stack))
  svg)

(defn pop [svg]
  (stack/pop (svg :stack))
  svg)

(def translated matrix/translate)
(def scaled matrix/scale)
(def rotated matrix/rotate)
(def id matrix/id)
(def compose stack/compose)

(defn with-transformation [svg mat f]
  (push svg)
  (stack/apply-mat (svg :stack) mat)
  (f)
  (pop svg))

(defmacro transformed [svg transformations & forms]
  ~(,with-transformation
     ,svg
     (,stack/compose ,;transformations)
     (fn []
       ,;forms)))

(defn translate [svg x y]
  (stack/translate (svg :stack) x y)
  svg)

(defn scale [svg x &opt y]
  (default y x)
  (stack/scale (svg :stack) x y)
  svg)

(defn rotate [svg theta]
  (stack/rotate (svg :stack) theta)
  svg)
