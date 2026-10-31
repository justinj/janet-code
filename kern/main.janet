(import spork/json)

# thanks ian henry

(defn capture-stderr [f & args]
  (def buf @"")
  (with-dyns [*err* buf *err-color* false]
    (f ;args))
  (string/slice buf 0 -2))

(defn chunk-string [str]
  (var unread true)
  (fn [buf _]
    (when unread
      (set unread false)
      (buffer/blit buf str))))

(defn evaluate [code env]
  (var result {:status :ok :result nil})

  (var captured-stdout @"")
  (put env :out captured-stdout)

  # we wrap this in a try so that we can throw from the error handlers and stop
  # execution.
  (try
    (run-context
      {:env env
       :chunks (chunk-string code)
       :fiber-flags :
       :on-status
       (fn [fiber value]
         (if (= :dead (fiber/status fiber))
           (set result {:status :ok :value value})
           (error (capture-stderr debug/stacktrace fiber value ""))))
       :on-parse-error
       (fn [parser where]
         (error
           (capture-stderr bad-parse parser where)))
       :on-compile-error
       (fn [msg fiber where line col]
         (error (capture-stderr bad-compile msg nil where line col)))})
    ([err] (set result {:status :error :error err})))

  (merge result {:stdout captured-stdout}))

# `input` is a JSON object with a key "code" that contains the code to be
# evaluated.
(defn handle [input env]
  (let [decoded (json/decode input)
        {"code" code} decoded]
    (def result (evaluate code env))
    (def rendered-result
      (case (result :status)
        :ok (let [value (result :value)]
              (cond
                (has-key? value :__svg) {"data" {"image/svg+xml" (:__svg value)}}
                {"data" {"text/plain" (string/format "%m" value)}}))
        :error
        (let [err (result :error)]
          {"error"
           {"ename" "JanetError"
            "evalue" (string/format "%m" err)
            "traceback" (string/split "\n" err)}})))
    (def rendered-result
      (merge rendered-result
             (if (empty? (result :stdout))
               {}
               {:stdout (result :stdout)})))
    (print (json/encode rendered-result))
    (file/flush stdout)))

(defn main [&]
  (def env (make-env root-env))
  (loop [line :iterate (file/read stdin :line)]
    (try
      (handle line env)
      ([err fiber]
       (def trace 
         (capture-stderr debug/stacktrace fiber err ""))
       (print
         (json/encode
           {"error"
            {"ename" "JanetError"
             "evalue" (string/format "%m" err)
             "traceback" (string/split "\n" trace)}}))
       (file/flush stdout)))))
