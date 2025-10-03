#lang racket
(require global)

;; This file demonstrates the improved error messages for define-global

;; Example 1: Correct usage
(define-global *good-example* 42
  "A valid number parameter"
  number?
  string->number
  '("-n" "--number"))

(printf "Good example value: ~a\n" (*good-example*))

;; The following examples would produce clear error messages if uncommented:

;; Example 2: Missing help string (not a string or list of strings)
#|
(define-global *bad-help* #f
  values  ; <- ERROR: help must be a string or list of strings
  boolean?
  string->boolean)
|#
;; Error message:
;; make-global: contract violation
;;   expected: (or/c string? (listof string?))
;;   given: #<procedure:values>
;;   argument position: 3rd

;; Example 3: Invalid more-commands (not a list)
#|
(define-global *bad-commands* #f
  "Valid help"
  boolean?
  string->boolean
  "-r")  ; <- ERROR: more-commands must be a list of strings
|#
;; Error message:
;; make-global: contract violation
;;   expected: (listof string?)
;;   given: "-r"
;;   argument position: 6th

;; Example 4: Invalid valid? parameter (not a procedure)
#|
(define-global *bad-validator* 10
  "Some help"
  'not-a-procedure  ; <- ERROR: valid? must be a procedure
  string->number)
|#
;; Error message:
;; make-global: contract violation
;;   expected: procedure?
;;   given: 'not-a-procedure
;;   argument position: 4th

;; Example 5: Invalid string->value parameter (not a procedure)
#|
(define-global *bad-converter* "test"
  "Some help"
  string?
  "not-a-procedure")  ; <- ERROR: string->value must be a procedure
|#
;; Error message:
;; make-global: contract violation
;;   expected: procedure?
;;   given: "not-a-procedure"
;;   argument position: 5th

;; Example 6: Help list containing non-strings
#|
(define-global *bad-help-list* 0
  '("Line 1" 42 "Line 3")  ; <- ERROR: all elements must be strings
  number?
  string->number)
|#
;; Error message:
;; make-global: contract violation
;;   expected: (or/c string? (listof string?))
;;   given: '("Line 1" 42 "Line 3")

(displayln "\nThe commented examples above show common mistakes and their clear error messages.")
(displayln "Uncomment any example to see the improved error message in action.")