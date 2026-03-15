;; FitSats Reward Pool
;; Receives slash penalties and distributes claimable rewards.

(define-constant ERR_INVALID_AMOUNT (err u100))
(define-constant ERR_NO_WINNERS (err u101))
(define-constant ERR_NOTHING_TO_CLAIM (err u102))

(define-data-var pool-balance uint u0)
(define-map pending-rewards principal uint)

(define-private (credit-winner (winner principal) (share uint))
  (let ((current (default-to u0 (map-get? pending-rewards winner))))
    (begin
      (map-set pending-rewards winner (+ current share))
      share)))

(define-public (receive-slash (amount uint) (sender principal))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (var-set pool-balance (+ (var-get pool-balance) amount))
    (ok { amount: amount, sender: sender })))

(define-public (sponsor-deposit (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (var-set pool-balance (+ (var-get pool-balance) amount))
    (ok true)))

(define-public (distribute-rewards (winners (list 200 principal)))
  (let ((winner-count (len winners)))
    (begin
      (asserts! (> winner-count u0) ERR_NO_WINNERS)
      (let ((share (unwrap! (calculate-winner-share winner-count) ERR_INVALID_AMOUNT)))
        (begin
          (fold credit-winner winners share)
          (var-set pool-balance (- (var-get pool-balance) (* share winner-count)))
          (ok share))))))

(define-public (claim-pending)
  (let ((pending (default-to u0 (map-get? pending-rewards tx-sender))))
    (begin
      (asserts! (> pending u0) ERR_NOTHING_TO_CLAIM)
      (map-delete pending-rewards tx-sender)
      ;; Token transfer is intentionally deferred to integration step.
      (ok pending))))

(define-read-only (get-pool-balance)
  (var-get pool-balance))

(define-read-only (calculate-winner-share (winner-count uint))
  (if (or (is-eq winner-count u0) (< (var-get pool-balance) winner-count))
    (err u100)
    (ok (/ (var-get pool-balance) winner-count))))
