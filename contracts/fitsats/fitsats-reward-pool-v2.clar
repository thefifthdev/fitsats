;; FitSats Reward Pool v2
;; Receives slash penalties, tracks per-token pools, and distributes claimable rewards.

(define-constant ERR_INVALID_AMOUNT (err u100))
(define-constant ERR_NO_WINNERS (err u101))
(define-constant ERR_NOTHING_TO_CLAIM (err u102))
(define-constant ERR_UNAUTHORIZED (err u103))
(define-constant ERR_TOKEN_NOT_CONFIGURED (err u104))
(define-constant ERR_UNKNOWN_TOKEN (err u105))

(define-data-var contract-owner principal tx-sender)
(define-data-var sbtc-token (optional principal) none)
(define-data-var usdcx-token (optional principal) none)
(define-data-var pool-sbtc uint u0)
(define-data-var pool-usdcx uint u0)

(define-map pending-rewards principal { sbtc: uint, usdcx: uint })

(define-private (self)
  (as-contract tx-sender))

(define-private (get-sbtc)
  (unwrap! (var-get sbtc-token) ERR_TOKEN_NOT_CONFIGURED))

(define-private (get-usdcx)
  (unwrap! (var-get usdcx-token) ERR_TOKEN_NOT_CONFIGURED))

(define-private (is-sbtc (token principal))
  (is-eq token (get-sbtc)))

(define-private (is-usdcx (token principal))
  (is-eq token (get-usdcx)))

(define-private (assert-known-token (token principal))
  (asserts! (or (is-sbtc token) (is-usdcx token)) ERR_UNKNOWN_TOKEN))

(define-private (get-pending (user principal))
  (default-to { sbtc: u0, usdcx: u0 } (map-get? pending-rewards user)))

(define-private (credit-winner-sbtc (winner principal) (share uint))
  (let ((current (get-pending winner)))
    (begin
      (map-set pending-rewards winner (merge current { sbtc: (+ (get sbtc current) share) }))
      share)))

(define-private (credit-winner-usdcx (winner principal) (share uint))
  (let ((current (get-pending winner)))
    (begin
      (map-set pending-rewards winner (merge current { usdcx: (+ (get usdcx current) share) }))
      share)))

(define-public (configure-tokens (new-sbtc principal) (new-usdcx principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (var-set sbtc-token (some new-sbtc))
    (var-set usdcx-token (some new-usdcx))
    (ok true)))

(define-public (receive-slash (token principal) (amount uint) (sender principal))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (assert-known-token token)
    (if (is-sbtc token)
      (var-set pool-sbtc (+ (var-get pool-sbtc) amount))
      (var-set pool-usdcx (+ (var-get pool-usdcx) amount)))
    (ok { amount: amount, sender: sender })))

(define-public (sponsor-deposit (token principal) (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (assert-known-token token)
    (try! (contract-call? token transfer amount tx-sender (self) none))
    (if (is-sbtc token)
      (var-set pool-sbtc (+ (var-get pool-sbtc) amount))
      (var-set pool-usdcx (+ (var-get pool-usdcx) amount)))
    (ok true)))

(define-public (distribute-rewards (token principal) (winners (list 200 principal)))
  (let ((winner-count (len winners)))
    (begin
      (asserts! (> winner-count u0) ERR_NO_WINNERS)
      (assert-known-token token)
      (let ((share (unwrap! (calculate-winner-share token winner-count) ERR_INVALID_AMOUNT)))
        (begin
          (if (is-sbtc token)
            (begin
              (fold credit-winner-sbtc winners share)
              (var-set pool-sbtc (- (var-get pool-sbtc) (* share winner-count))))
            (begin
              (fold credit-winner-usdcx winners share)
              (var-set pool-usdcx (- (var-get pool-usdcx) (* share winner-count)))))
          (ok share))))))

(define-public (claim-pending)
  (let ((pending (get-pending tx-sender)))
    (begin
      (asserts! (or (> (get sbtc pending) u0) (> (get usdcx pending) u0)) ERR_NOTHING_TO_CLAIM)
      (map-delete pending-rewards tx-sender)
      (let ((user tx-sender))
        (begin
          (if (> (get sbtc pending) u0)
            (try! (as-contract (contract-call? (get-sbtc) transfer (get sbtc pending) tx-sender user none)))
            (ok true))
          (if (> (get usdcx pending) u0)
            (try! (as-contract (contract-call? (get-usdcx) transfer (get usdcx pending) tx-sender user none)))
            (ok true))
          (ok pending))))))

(define-read-only (get-pool-balances)
  { sbtc: (var-get pool-sbtc), usdcx: (var-get pool-usdcx) })

(define-read-only (calculate-winner-share (token principal) (winner-count uint))
  (if (is-eq winner-count u0)
    (err u100)
    (if (is-sbtc token)
      (if (< (var-get pool-sbtc) winner-count)
        (err u100)
        (ok (/ (var-get pool-sbtc) winner-count)))
      (if (< (var-get pool-usdcx) winner-count)
        (err u100)
        (ok (/ (var-get pool-usdcx) winner-count))))))
