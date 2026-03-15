;; FitSats Oracle Consumer
;; Verifies workout proofs and prevents replay.

(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_REPLAY (err u101))
(define-constant ERR_INVALID_SIGNATURE (err u102))

(define-data-var contract-owner principal tx-sender)
(define-data-var oracle-pubkey (buff 33) 0x020000000000000000000000000000000000000000000000000000000000000000)

(define-map used-proofs
  { user: principal, timestamp: uint }
  bool)

(define-public (verify-workout-proof
  (proof (buff 65))
  (user principal)
  (hash (buff 32))
  (ts uint))
  (begin
    (asserts! (is-none (map-get? used-proofs { user: user, timestamp: ts })) ERR_REPLAY)
    (asserts! (secp256k1-verify hash proof (var-get oracle-pubkey)) ERR_INVALID_SIGNATURE)
    (map-set used-proofs { user: user, timestamp: ts } true)
    (ok true)))

(define-public (update-oracle-pubkey (new-pubkey (buff 33)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (var-set oracle-pubkey new-pubkey)
    (ok true)))

(define-read-only (get-oracle-pubkey)
  (var-get oracle-pubkey))

(define-read-only (is-proof-used (user principal) (timestamp uint))
  (default-to false (map-get? used-proofs { user: user, timestamp: timestamp })))
