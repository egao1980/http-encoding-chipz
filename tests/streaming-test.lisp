(in-package #:http-encoding-chipz/tests)

;;; http-protocol#47: DECODE-CONTENT-CODING's stream hands each flushed block
;;; to STREAM-READ-AVAILABLE and LISTEN before the server sends the next.
;;; The paced source signals WOULD-BLOCK on any read past what it released.

(defparameter *fixtures* '((:gzip . :gzip) (:deflate . :zlib))
  "Coding → flushed fixture in compression-protocol/testing.")

(deftest decoding-stream-streams-each-flushed-block
  (loop for (coding . fixture) in *fixtures*
        do (testing (string-downcase (symbol-name coding))
             (let* ((source (compression-protocol/testing:make-paced-source
                             (compression-protocol/testing:flushed-chunks fixture)))
                    (stream (http-protocol:decode-content-coding coding source))
                    (events compression-protocol/testing:*paced-events*))
               (loop for event in events
                     for n from 1
                     do (ok (equalp (compression-protocol/testing:read-available-octets
                                     stream)
                                    event)
                            (format nil "event ~D before the next block" n))
                        (ok (not (listen stream)) "LISTEN is false while the server pauses")
                        (compression-protocol/testing:release-chunk source)
                        (when (< n (length events))
                          (ok (listen stream) "LISTEN is true once the next block is there")))
               (ok (zerop (length (compression-protocol/testing:read-available-octets
                                   stream)))
                   "0 octets at the end")))))
