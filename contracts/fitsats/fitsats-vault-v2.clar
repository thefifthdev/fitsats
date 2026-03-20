;; FitSats Vault v2
;; Manages challenge enrollment, proof submission, slashing, rewards, and SIP-010 token transfers.

(define-constant ERR_INVALID_AMOUNT (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_JOINED (err u102))
(define-constant ERR_ORACLE_REJECTED (err u103))
(define-constant ERR_NOTHING_STAKED (err u104))
(define-constant ERR_TOKEN_NOT_CONFIGURED (err u105))
(define-constant ERR_UNAUTHORIZED (err u106))

(define-constant SLASH_RATE_BPS u1000)
(define-constant EXIT_PENALTY_BPS u2000)
(define-constant BPS_DENOMINATOR u10000)

(define-data-var contract-owner principal tx-sender)
(define-data-var sbtc-token (optional principal) none)
(define-data-var usdcx-token (optional principal) none)

(define-map vaults principal {
  challenge-id: uint,
  sbtc-staked: uint,
  usdcx-staked: uint,
  streak: uint,
  last-proof-ts: uint,
  slash-total: uint
})

(define-private (self)
  (as-contract tx-sender))

(define-private (get-sbtc)
  (unwrap! (var-get sbtc-token) ERR_TOKEN_NOT_CONFIGURED))

(define-private (get-usdcx)
  (unwrap! (var-get usdcx-token) ERR_TOKEN_NOT_CONFIGURED))

(define-private (get-vault-or-err (user principal))
  (match (map-get? vaults user)
    vault (ok vault)
    ERR_NOT_FOUND))

(define-private (transfer-in (token principal) (amount uint))
  (if (> amount u0)
    (contract-call? token transfer amount tx-sender (self) none)
    (ok true)))

(define-private (transfer-out (token principal) (amount uint) (recipient principal))
  (if (> amount u0)
    (as-contract (contract-call? token transfer amount tx-sender recipient none))
    (ok true)))

(define-public (configure-tokens (new-sbtc principal) (new-usdcx principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (var-set sbtc-token (some new-sbtc))
    (var-set usdcx-token (some new-usdcx))
    (ok true)))

(define-public (join-challenge (challenge-id uint) (sbtc-amount uint) (usdcx-amount uint))
  (begin
    (asserts! (or (> sbtc-amount u0) (> usdcx-amount u0)) ERR_INVALID_AMOUNT)
    (asserts! (is-none (map-get? vaults tx-sender)) ERR_ALREADY_JOINED)
    (try! (transfer-in (get-sbtc) sbtc-amount))
    (try! (transfer-in (get-usdcx) usdcx-amount))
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
    (let (
      (slash-sbtc (/ (* (get sbtc-staked vault) SLASH_RATE_BPS) BPS_DENOMINATOR))
      (slash-usdcx (/ (* (get usdcx-staked vault) SLASH_RATE_BPS) BPS_DENOMINATOR))
    )
      (begin
        (asserts! (or (> slash-sbtc u0) (> slash-usdcx u0)) ERR_NOTHING_STAKED)
        (map-set vaults user (merge vault {
          sbtc-staked: (- (get sbtc-staked vault) slash-sbtc),
          usdcx-staked: (- (get usdcx-staked vault) slash-usdcx),
          slash-total: (+ (get slash-total vault) slash-sbtc)
        }))
        (if (> slash-sbtc u0)
          (begin
            (try! (transfer-out (get-sbtc) slash-sbtc .fitsats-reward-pool-v2))
            (try! (contract-call? .fitsats-reward-pool-v2 receive-slash (get-sbtc) slash-sbtc user)))
          (ok true))
        (if (> slash-usdcx u0)
          (begin
            (try! (transfer-out (get-usdcx) slash-usdcx .fitsats-reward-pool-v2))
            (try! (contract-call? .fitsats-reward-pool-v2 receive-slash (get-usdcx) slash-usdcx user)))
          (ok true))
        (ok { slash-sbtc: slash-sbtc, slash-usdcx: slash-usdcx })))))

(define-public (claim-rewards)
  (contract-call? .fitsats-reward-pool-v2 claim-pending))

(define-public (exit-early)
  (let ((vault (try! (get-vault-or-err tx-sender))))
    (let (
      (penalty-sbtc (/ (* (get sbtc-staked vault) EXIT_PENALTY_BPS) BPS_DENOMINATOR))
      (penalty-usdcx (/ (* (get usdcx-staked vault) EXIT_PENALTY_BPS) BPS_DENOMINATOR))
    )
      (begin
        (map-delete vaults tx-sender)
        (if (> penalty-sbtc u0)
          (begin
            (try! (transfer-out (get-sbtc) penalty-sbtc .fitsats-reward-pool-v2))
            (try! (contract-call? .fitsats-reward-pool-v2 receive-slash (get-sbtc) penalty-sbtc tx-sender)))
          (ok true))
        (if (> penalty-usdcx u0)
          (begin
            (try! (transfer-out (get-usdcx) penalty-usdcx .fitsats-reward-pool-v2))
            (try! (contract-call? .fitsats-reward-pool-v2 receive-slash (get-usdcx) penalty-usdcx tx-sender)))
          (ok true))
        (try! (transfer-out (get-sbtc) (- (get sbtc-staked vault) penalty-sbtc) tx-sender))
        (try! (transfer-out (get-usdcx) (- (get usdcx-staked vault) penalty-usdcx) tx-sender))
        (ok {
          returned-sbtc: (- (get sbtc-staked vault) penalty-sbtc),
          returned-usdcx: (- (get usdcx-staked vault) penalty-usdcx),
          penalty-sbtc: penalty-sbtc,
          penalty-usdcx: penalty-usdcx
        })))))

(define-read-only (get-vault-status (user principal))
  (map-get? vaults user))

(define-read-only (get-token-config)
  { sbtc: (var-get sbtc-token), usdcx: (var-get usdcx-token) })

(define-read-only (calculate-slash-amounts (user principal))
  (match (map-get? vaults user)
    vault {
      sbtc: (/ (* (get sbtc-staked vault) SLASH_RATE_BPS) BPS_DENOMINATOR),
      usdcx: (/ (* (get usdcx-staked vault) SLASH_RATE_BPS) BPS_DENOMINATOR)
    }
    { sbtc: u0, usdcx: u0 }))
