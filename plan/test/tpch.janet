(def region-table
  {:name :region
   :columns [{:name :r_regionkey :type :int :nullable false}
             {:name :r_name :type :string :nullable false}
             {:name :r_comment :type :string :nullable false}]
   :pk [:r_regionkey]
   :fks []})

(def nation-table
  {:name :nation
   :columns [{:name :n_name :type :string :nullable false}
             {:name :n_nationkey :type :int :nullable false}
             {:name :n_regionkey :type :int :nullable false}
             {:name :n_comment :type :string :nullable false}]
   :pk [:n_nationkey]
   :fks [{:columns [:n_regionkey]
          :references {:table :region :columns [:r_regionkey]}}]})

(def supplier-table
  {:name :supplier
   :columns [{:name :s_suppkey :type :int :nullable false}
             {:name :s_name :type :string :nullable false}
             {:name :s_address :type :string :nullable false}
             {:name :s_nationkey :type :int :nullable false}
             {:name :s_phone :type :string :nullable false}
             {:name :s_acctbal :type :decimal :nullable false}
             {:name :s_comment :type :string :nullable false}]
   :pk [:s_suppkey]
   :fks [{:columns [:s_nationkey]
          :references {:table :nation :columns [:n_nationkey]}}]})

(def customer-table
  {:name :customer
   :columns [{:name :c_custkey :type :int :nullable false}
             {:name :c_name :type :string :nullable false}
             {:name :c_address :type :string :nullable false}
             {:name :c_nationkey :type :int :nullable false}
             {:name :c_phone :type :string :nullable false}
             {:name :c_acctbal :type :decimal :nullable false}
             {:name :c_mktsegment :type :string :nullable false}
             {:name :c_comment :type :string :nullable false}]
   :pk [:c_custkey]
   :fks [{:columns [:c_nationkey]
          :references {:table :nation :columns [:n_nationkey]}}]})

(def part-table
  {:name :part
   :columns [{:name :p_partkey :type :int :nullable false}
             {:name :p_name :type :string :nullable false}
             {:name :p_mfgr :type :string :nullable false}
             {:name :p_brand :type :string :nullable false}
             {:name :p_type :type :string :nullable false}
             {:name :p_size :type :int :nullable false}
             {:name :p_container :type :string :nullable false}
             {:name :p_retailprice :type :decimal :nullable false}
             {:name :p_comment :type :string :nullable false}]
   :pk [:p_partkey]
   :fks []})

(def partsupp-table
  {:name :partsupp
   :columns [{:name :ps_partkey :type :int :nullable false}
             {:name :ps_suppkey :type :int :nullable false}
             {:name :ps_availqty :type :int :nullable false}
             {:name :ps_supplycost :type :decimal :nullable false}
             {:name :ps_comment :type :string :nullable false}]
   :pk [:ps_partkey :ps_suppkey]
   :fks [{:columns [:ps_partkey]
          :references {:table :part :columns [:p_partkey]}}
         {:columns [:ps_suppkey]
          :references {:table :supplier :columns [:s_suppkey]}}]})

(def orders-table
  {:name :orders
   :columns [{:name :o_orderkey :type :int :nullable false}
             {:name :o_custkey :type :int :nullable false}
             {:name :o_orderstatus :type :string :nullable false}
             {:name :o_totalprice :type :decimal :nullable false}
             {:name :o_orderdate :type :date :nullable false}
             {:name :o_orderpriority :type :string :nullable false}
             {:name :o_clerk :type :string :nullable false}
             {:name :o_shippriority :type :int :nullable false}
             {:name :o_comment :type :string :nullable false}]
   :pk [:o_orderkey]
   :fks [{:columns [:o_custkey]
          :references {:table :customer :columns [:c_custkey]}}]})

(def lineitem-table
  {:name :lineitem
   :columns [{:name :l_orderkey :type :int :nullable false}
             {:name :l_partkey :type :int :nullable false}
             {:name :l_suppkey :type :int :nullable false}
             {:name :l_linenumber :type :int :nullable false}
             {:name :l_quantity :type :decimal :nullable false}
             {:name :l_extendedprice :type :decimal :nullable false}
             {:name :l_discount :type :decimal :nullable false}
             {:name :l_tax :type :decimal :nullable false}
             {:name :l_returnflag :type :string :nullable false}
             {:name :l_linestatus :type :string :nullable false}
             {:name :l_shipdate :type :date :nullable false}
             {:name :l_commitdate :type :date :nullable false}
             {:name :l_receiptdate :type :date :nullable false}
             {:name :l_shipinstruct :type :string :nullable false}
             {:name :l_shipmode :type :string :nullable false}
             {:name :l_comment :type :string :nullable false}]
   :pk [:l_orderkey :l_linenumber]
   :fks [{:columns [:l_orderkey]
          :references {:table :orders :columns [:o_orderkey]}}
         {:columns [:l_partkey]
          :references {:table :part :columns [:p_partkey]}}
         {:columns [:l_suppkey]
          :references {:table :supplier :columns [:s_suppkey]}}
         {:columns [:l_partkey :l_suppkey]
          :references {:table :partsupp :columns [:ps_partkey :ps_suppkey]}}]})

(def schema
  {:tables [region-table
            nation-table
            supplier-table
            customer-table
            part-table
            partsupp-table
            orders-table
            lineitem-table]})
