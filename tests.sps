#!r6rs

;; © 2024 Marc Nieper-Wißkirchen.

;; Permission is hereby granted, free of charge, to any person
;; obtaining a copy of this software and associated documentation
;; files (the "Software"), to deal in the Software without
;; restriction, including without limitation the rights to use, copy,
;; modify, merge, publish, distribute, sublicense, and/or sell copies
;; of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:

;; The above copyright notice and this permission notice (including
;; the next paragraph) shall be included in all copies or substantial
;; portions of the Software.

;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
;; EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
;; MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
;; NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
;; BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
;; ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
;; CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;; SOFTWARE.

;; SPDX-FileCopyrightText: 2024 Marc Nieper-Wißkirchen
;; SPDX-License-Identifier: MIT

(import
  (rnrs)
  (only (chezscheme) collect collect-maximum-generation)
  (srfi :254))

(define k1 (vector #f))

(define e1 (make-ephemeron k1 'foo))

;; Registration returns a transport cell even for an immediate key.
(let ([g (make-transport-cell-guardian)])
  (for-each
    (lambda (key)
      (let ([cell (g key 'value)])
        (assert (transport-cell? cell))
        (assert (not (transport-cell-broken? cell)))
        (assert (eqv? (transport-cell-key cell) key))
        (assert (eq? (transport-cell-value cell) 'value))))
    '(17 #f #\a)))

(assert (eqv? (ephemeron-ref e1 k1) 'foo))
(assert (eqv? (ephemeron-ref e1 (vector #f) 'bar) 'bar))
(assert (not (ephemeron-ref e1 (vector #f))))

;; Retrieving a transport cell removes it from its guardian.
(let* ([guardian (make-transport-cell-guardian)]
       [key (vector #f)]
       [cell (guardian key 'foo)])
  (collect (collect-maximum-generation))
  (assert (eq? (guardian) cell))
  (collect (collect-maximum-generation))
  (assert (not (guardian)))
  (reference-barrier cell)
  (reference-barrier key))
