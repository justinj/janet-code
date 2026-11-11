(import "test/tpch.janet")

(def sqlmap
  {:select [:a :b :c]
   :from [:foo]
   :where [:= :foo.a "baz"]})

(def ident ~(some (+ :w "-" "_")))

(def identifier
  ~(+
    # Bare identifier with no qualification.
    (/ 
      (sequence (<- ,ident) -1)
      ,(fn [id] {:ident (keyword id)}))
    # Identifier with a table qualification.
    (/
      (sequence 
        (<- ,ident) "." (<- ,ident)
        -1)
      ,|{:ident (keyword $1) :table (keyword $0)})))

(defn uniq-name [name]
  (keyword (string name (gensym))))

(def ctx-proto
  @{:new-column (fn [self name]
                  (update self :col-id inc)
                  (dec (self :col-id))
                  (uniq-name name))})

(defn new-ctx [schema]
  (table/setproto
    @{:col-id 0
      :schema schema}
    ctx-proto))

(defn parse-identifier [ident]
  (let [ident (string ident)]
    (when-let [result (peg/match identifier ident)]
      (result 0))))

(defn find-table [ctx table-name]
  (find |(= table-name ($ :name))
        ((ctx :schema) :tables)))

# plan- function return a tuple of
# (expr, cols)

(defn plan-rel [ctx rel]
  (cond
    # A keyword is a table reference.
    (keyword? rel)
    (if-let [tab (find-table ctx rel)]
      (let [cols (map |[($ :name) (:new-column ctx ($ :name))] (tab :columns))]
        # These two uses of `cols` are subtly different: the one in the scan
        # operator maps the underlying names in the table to the corresponding
        # column ids, while the one in the return maps the lexical names as
        # they will be referenced by other parts of the query to the column
        # ids.
        [[:scan {:cols cols} rel] cols])
      (errorf "no table named %q" rel))))

(defn plan-expr [ctx scope e]
  (cond
    # Bare keywords are a column reference, so we need to look them up in the
    # scope and resolve them to their ids.
    (keyword? e)
    (do
      (if-let [[_ id] (find |(= e ($ 0)) scope)]
        id
        (errorf "no col named %q" e)))
    # Bare numbers are literals.
    (number? e) e
    # Tuples are function calls. Leave the head unchanged and recursively build
    # the inputs.
    (tuple? e) (let [[head & rst] e]
                 (apply tuple head (map |(plan-expr ctx scope $) rst)))))

(defn set-of [xs]
  (tabseq [x :in xs] x true))

(defn plan-select [ctx select]
  (let [{:select cols
         :from rels
         :where p} select]

    (var joined [:const [[]]])
    (def out-cols @[])
    (each rel rels
      (def [planned cols] (plan-rel ctx rel))
      (set joined [:join [] joined planned])
      (array/concat out-cols cols))

    (def predicate (plan-expr ctx out-cols p))
    (def filtered [:select predicate joined])

    (def projected? (set-of cols))
    (def projected [:project projected? filtered])

    (def out-cols (filter |(projected? ($ 0)) out-cols))

    [projected out-cols]))

(defn plan [ctx q]
  (cond
    (has-key? q :select) (plan-select ctx q)))

(def q
  {:select [:r_regionkey]
   :from [:region :nation]
   :where [:= :r_regionkey 5]})

(def ctx (new-ctx tpch/schema))

(printf "%m" (plan ctx q))

# (pp (parse-identifier :foo))
#
# (pp sqlmap)
