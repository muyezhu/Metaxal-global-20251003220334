#lang racket/base

(require rackunit)

(define (eval-with-global stx)
  (parameterize ([current-namespace (make-base-namespace)])
    (namespace-require 'global)
    (eval stx)))

(check-exn
 (λ (exn)
   (and (exn:fail:contract? exn)
        (regexp-match? #rx"help argument must be a string or list of strings"
                       (exn-message exn))))
 (λ ()
   (eval-with-global
    '(define-global *truc* #f
       values
       values
       '("-r")))))

(check-exn
 (λ (exn)
   (and (exn:fail:contract? exn)
        (regexp-match? #rx"more-commands must be a list of strings"
                       (exn-message exn))))
 (λ ()
   (eval-with-global
    '(define-global *truc* #f
       ""
       values
       values
       "-r"))))
