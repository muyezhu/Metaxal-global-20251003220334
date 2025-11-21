#lang racket/base

(require rackunit
         global)

(define (fresh-namespace-eval stx)
  (parameterize ([current-namespace (make-base-namespace)])
    (namespace-require 'global)
    (eval stx)))

(define (contract-exn/p message-rx)
  (λ (exn)
    (and (exn:fail:contract? exn)
         (regexp-match? message-rx (exn-message exn)))))

(define (check-define-global-error stx message-rx)
  (check-exn (contract-exn/p message-rx)
             (λ () (fresh-namespace-eval stx))))

;; Successful definitions still behave as expected.
(check-equal?
 (fresh-namespace-eval
  '(begin
     (define-global *burgers* 1
       "help"
       exact-nonnegative-integer?
       string->number
       '("-b" "--burgers"))
     (*burgers*)))
 1)

;; Errors reported through define-global mention define-global.
(check-define-global-error
 '(define-global *bad-help* #f
    values
    values
    '("-r"))
 #rx"define-global: help argument must be a string or list of strings")

(check-define-global-error
 '(define-global *bad-help-list* 0
    '("ok" 42)
    exact-integer?
    string->number)
 #rx"define-global: help argument must be a string or list of strings")

(check-define-global-error
 '(define-global *bad-valid* 0
    "help"
    'not-a-proc
    string->number)
 #rx"define-global: contract violation")

(check-define-global-error
 '(define-global *bad-string->value* "value"
    "help"
    string?
    'not-a-proc)
 #rx"define-global: contract violation")

(check-define-global-error
 '(define-global *bad-more* #f
    ""
    values
    values
    "-r")
 #rx"define-global: more-commands must be a list of strings")

(check-define-global-error
 '(define-global *bad-more-entries* #f
    ""
    values
    values
    '("--flag" 42))
 #rx"define-global: more-commands must be a list of strings")

;; make-global reports its own name when used directly.
(check-exn
 (contract-exn/p #rx"make-global: help argument must be a string or list of strings")
 (λ ()
   (make-global 'name #f values values values)))

(check-exn
 (contract-exn/p #rx"make-global: contract violation")
 (λ ()
   (make-global 42 #f "" values values)))

(check-exn
 (contract-exn/p #rx"custom-who: more-commands must be a list of strings")
 (λ ()
   (make-global 'name #f "" values values "-r" #:who 'custom-who)))
