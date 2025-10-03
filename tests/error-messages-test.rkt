#lang racket
(require rackunit
         global)

;; Test suite for improved error messages in define-global

(define-test-suite error-messages-tests
  
  ;; Test that valid definitions work
  (test-case "Valid global with string help"
    (check-not-exn
     (λ ()
       (make-global '*test-valid-1* #f "help text" boolean? string->boolean))))
  
  (test-case "Valid global with list help"
    (check-not-exn
     (λ ()
       (make-global '*test-valid-2* 10 
                    '("Line 1 of help" "Line 2 of help")
                    number? string->number))))
  
  (test-case "Valid global with more-commands"
    (check-not-exn
     (λ ()
       (make-global '*test-valid-3* "test" 
                    "help" 
                    string? 
                    values
                    '("-t" "--test")))))
  
  ;; Test error cases with improved messages
  (test-case "Error when help is not a string or list of strings"
    (check-exn
     (λ (e) 
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation" 
                          (exn-message e))
            (regexp-match? #rx"expected: \\(or/c string\\? \\(listof string\\?\\)\\)"
                          (exn-message e))
            (regexp-match? #rx"given: #<procedure:values>"
                          (exn-message e))
            (regexp-match? #rx"argument position: 3rd"
                          (exn-message e))))
     (λ ()
       (make-global '*test-bad-help* #f values boolean? string->boolean))))
  
  (test-case "Error when more-commands is not a list"
    (check-exn
     (λ (e)
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation"
                          (exn-message e))
            (regexp-match? #rx"expected: \\(listof string\\?\\)"
                          (exn-message e))
            (regexp-match? #rx"given: \"-r\""
                          (exn-message e))
            (regexp-match? #rx"argument position: 6th"
                          (exn-message e))))
     (λ ()
       (make-global '*test-bad-more* #f "help" boolean? string->boolean "-r"))))
  
  (test-case "Error when more-commands contains non-strings"
    (check-exn
     (λ (e)
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation"
                          (exn-message e))
            (regexp-match? #rx"expected: \\(listof string\\?\\)"
                          (exn-message e))))
     (λ ()
       (make-global '*test-bad-more-2* #f "help" boolean? string->boolean '("-r" 123)))))
  
  (test-case "Error when name is not a symbol"
    (check-exn
     (λ (e)
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation"
                          (exn-message e))
            (regexp-match? #rx"expected: symbol\\?"
                          (exn-message e))
            (regexp-match? #rx"argument position: 1st"
                          (exn-message e))))
     (λ ()
       (make-global "not-a-symbol" #f "help" boolean? string->boolean))))
  
  (test-case "Error when valid? is not a procedure"
    (check-exn
     (λ (e)
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation"
                          (exn-message e))
            (regexp-match? #rx"expected: procedure\\?"
                          (exn-message e))
            (regexp-match? #rx"argument position: 4th"
                          (exn-message e))))
     (λ ()
       (make-global '*test-bad-valid* #f "help" 'not-a-proc string->boolean))))
  
  (test-case "Error when string->value is not a procedure"
    (check-exn
     (λ (e)
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation"
                          (exn-message e))
            (regexp-match? #rx"expected: procedure\\?"
                          (exn-message e))
            (regexp-match? #rx"argument position: 5th"
                          (exn-message e))))
     (λ ()
       (make-global '*test-bad-string* #f "help" boolean? "not-a-proc"))))
  
  (test-case "Error when help is a list containing non-strings"
    (check-exn
     (λ (e)
       (and (exn:fail:contract? e)
            (regexp-match? #rx"make-global: contract violation"
                          (exn-message e))
            (regexp-match? #rx"expected: \\(or/c string\\? \\(listof string\\?\\)\\)"
                          (exn-message e))))
     (λ ()
       (make-global '*test-bad-help-list* #f '("valid" 42 "string") boolean? string->boolean)))))

;; Run the tests
(require rackunit/text-ui)
(run-tests error-messages-tests)