;; FitSats Vault
;; Manages challenge enrollment, proof-submission, slashing, and user status.

(define-constant ERR_INVALID_AMOUNT (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_JOINED (err u102))
(define-constant ERR_ORACLE_REJECTED (err u103))
(define-constant ERR_NOTHING_STAKED (err u104))

(define-constant SLASH_RATE_BPS u1000)
(define-constant BPS_DENOMINATOR u10000)

(define-map vaults principal {
  challenge-id: uint,
  sbtc-staked: uint,
  usdcx-staked: uint,
  streak: uint,
  last-proof-ts: uint,
  slash-total: uint
})

(define-private (get-vault-or-err (user principal))
  (match (map-get? vaults user)
    vault (ok vault)
    ERR_NOT_FOUND))

(define-public (join-challenge (challenge-id uint) (sbtc-amount uint) (usdcx-amount uint))
  (begin
    (asserts! (or (> sbtc-amount u0) (> usdcx-amount u0)) ERR_INVALID_AMOUNT)
    (asserts! (is-none (map-get? vaults tx-sender)) ERR_ALREADY_JOINED)
    ;; Token transfer hooks (sBTC/USDCx) are deferred until integration wiring.
    (map-set vaults tx-sender {
      challenge-id: challenge-id,
      sbtc-staked: sbtc-amount,
      usdcx-staked: usdcx-amount,
      streak: u0,
      last-proof-ts: u0,
      slash-total: u0
    })
    (ok true)))

(define-public (submit-workout-proof (proof (buff 65)) (workout-hash (buff 32)) (timestamp uint))
  (let ((vault (try! (get-vault-or-err tx-sender))))
    (begin
      (asserts!
        (is-ok (contract-call? .fitsats-oracle-consumer verify-workout-proof proof tx-sender workout-hash timestamp))
        ERR_ORACLE_REJECTED)
      (map-set vaults tx-sender (merge vault {
        streak: (+ (get streak vault) u1),
        last-proof-ts: timestamp
      }))
      (ok true))))

(define-public (check-and-slash (user principal))
  (let ((vault (try! (get-vault-or-err user))))
    (let ((slash-sbtc (/ (* (get sbtc-staked vault) SLASH_RATE_BPS) BPS_DENOMINATOR)))
      (begin
        (asserts! (> slash-sbtc u0) ERR_NOTHING_STAKED)
        (map-set vaults user (merge vault {
          sbtc-staked: (- (get sbtc-staked vault) slash-sbtc),
          slash-total: (+ (get slash-total vault) slash-sbtc)
        }))
        (try! (contract-call? .fitsats-reward-pool receive-slash slash-sbtc user))
        (ok slash-sbtc)))))

(define-public (claim-rewards)
  (contract-call? .fitsats-reward-pool claim-pending))

(define-public (exit-early)
  (let ((vault (try! (get-vault-or-err tx-sender))))
    (let ((penalty (/ (* (get sbtc-staked vault) u2000) BPS_DENOMINATOR)))
      (begin
        (map-delete vaults tx-sender)
        (try! (contract-call? .fitsats-reward-pool receive-slash penalty tx-sender))
        (ok {
          returned-sbtc: (- (get sbtc-staked vault) penalty),
          returned-usdcx: (get usdcx-staked vault),
          penalty: penalty
        })))))

(define-read-only (get-vault-status (user principal))
  (map-get? vaults user))

(define-read-only (calculate-slash-amount (user principal))
  (match (map-get? vaults user)
    vault (/ (* (get sbtc-staked vault) SLASH_RATE_BPS) BPS_DENOMINATOR)
    u0))
