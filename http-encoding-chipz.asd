(defsystem "http-encoding-chipz"
  :version "0.1.4"
  :description "gzip/deflate Content-Encoding adapter over compression-protocol"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("http-protocol" (:version "compression-protocol" "0.6.0")
               (:version "compression-backend-chipz" "0.6.1"))

  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "backend"))
  :in-order-to ((test-op (test-op "http-encoding-chipz/tests"))))

(defsystem "http-encoding-chipz/tests"
  :depends-on ("http-encoding-chipz" "http-protocol/conformance" "compression-protocol/testing" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "conformance")
               (:file "streaming-test")
               (:file "live-decode-test"))
  :perform (test-op (o c)
                    (unless (and (symbol-call :http-encoding-chipz/tests :run-conformance)
                                 (symbol-call :rove :run c))
                      (error "http-protocol/conformance failed for chipz"))))
