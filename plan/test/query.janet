(import tester)
(import ../query :as query)

(tester/start-suite "ident parser")

(def cases [[:foo {:ident :foo}]
            [:table-name.a {:ident :a :table :table-name}]])

(each [input expected] cases
  (def actual (query/parse-identifier input))
  (tester/test (describe input)
    (tester/is (deep= expected actual))))

(tester/end-suite)
