;; Grovia Resource Management Contract
;; A community garden system for handling seed investments, harvest distributions, and gardener coordination

;; Constants
(define-constant HEAD_GARDENER tx-sender)
(define-constant ERR_NOT_PERMITTED (err u400))
(define-constant ERR_INSUFFICIENT_SEEDS (err u401))
(define-constant ERR_INVALID_SEED_COUNT (err u402))
(define-constant ERR_GARDEN_CLOSED (err u403))
(define-constant ERR_GARDENER_ALREADY_REGISTERED (err u404))
(define-constant ERR_GARDENER_NOT_REGISTERED (err u405))

;; Data Variables
(define-data-var seed-bank-total uint u0)
(define-data-var garden-closed-for-season bool false)
(define-data-var total-seed-investments uint u0)
(define-data-var total-harvest-distributed uint u0)

;; Data Maps
(define-map registered-gardeners principal bool)
(define-map gardener-seed-contributions principal uint)
(define-map harvest-distributions principal uint)

;; Private Functions
(define-private (is-gardener-registered (gardener principal))
  (default-to false (map-get? registered-gardeners gardener)))

(define-private (is-head-gardener (gardener principal))
  (is-eq gardener HEAD_GARDENER))

;; Public Functions

;; Initialize community garden (can only be called once by head gardener)
(define-public (establish-community-garden)
  (begin
    (asserts! (is-head-gardener tx-sender) ERR_NOT_PERMITTED)
    (map-set registered-gardeners HEAD_GARDENER true)
    (ok true)))

;; Contribute seeds to community garden
(define-public (contribute-seeds (seed-count uint))
  (begin
    (asserts! (> seed-count u0) ERR_INVALID_SEED_COUNT)
    (asserts! (not (var-get garden-closed-for-season)) ERR_GARDEN_CLOSED)
    (try! (stx-transfer? seed-count tx-sender (as-contract tx-sender)))
    (var-set seed-bank-total (+ (var-get seed-bank-total) seed-count))
    (var-set total-seed-investments (+ (var-get total-seed-investments) seed-count))
    (map-set gardener-seed-contributions tx-sender 
      (+ (default-to u0 (map-get? gardener-seed-contributions tx-sender)) seed-count))
    (ok seed-count)))

;; Collect harvest share (registered gardeners only)
(define-public (collect-harvest (harvest-amount uint))
  (begin
    (asserts! (> harvest-amount u0) ERR_INVALID_SEED_COUNT)
    (asserts! (or (is-gardener-registered tx-sender) (is-head-gardener tx-sender)) ERR_NOT_PERMITTED)
    (asserts! (not (var-get garden-closed-for-season)) ERR_GARDEN_CLOSED)
    (asserts! (>= (var-get seed-bank-total) harvest-amount) ERR_INSUFFICIENT_SEEDS)
    (try! (as-contract (stx-transfer? harvest-amount tx-sender tx-sender)))
    (var-set seed-bank-total (- (var-get seed-bank-total) harvest-amount))
    (var-set total-harvest-distributed (+ (var-get total-harvest-distributed) harvest-amount))
    (map-set harvest-distributions tx-sender 
      (+ (default-to u0 (map-get? harvest-distributions tx-sender)) harvest-amount))
    (ok harvest-amount)))

;; Emergency seed distribution (head gardener only)
(define-public (emergency-seed-distribution (seed-amount uint) (beneficiary principal))
  (begin
    (asserts! (is-head-gardener tx-sender) ERR_NOT_PERMITTED)
    (asserts! (> seed-amount u0) ERR_INVALID_SEED_COUNT)
    (asserts! (>= (var-get seed-bank-total) seed-amount) ERR_INSUFFICIENT_SEEDS)
    (try! (as-contract (stx-transfer? seed-amount tx-sender beneficiary)))
    (var-set seed-bank-total (- (var-get seed-bank-total) seed-amount))
    (var-set total-harvest-distributed (+ (var-get total-harvest-distributed) seed-amount))
    (ok seed-amount)))

;; Register new gardener
(define-public (register-gardener (new-gardener principal))
  (begin
    (asserts! (is-head-gardener tx-sender) ERR_NOT_PERMITTED)
    (asserts! (not (is-gardener-registered new-gardener)) ERR_GARDENER_ALREADY_REGISTERED)
    (map-set registered-gardeners new-gardener true)
    (ok true)))

;; Unregister gardener
(define-public (unregister-gardener (gardener principal))
  (begin
    (asserts! (is-head-gardener tx-sender) ERR_NOT_PERMITTED)
    (asserts! (is-gardener-registered gardener) ERR_GARDENER_NOT_REGISTERED)
    (map-delete registered-gardeners gardener)
    (ok true)))

;; Open/close garden for season
(define-public (set-garden-season-status (closed-for-season bool))
  (begin
    (asserts! (is-head-gardener tx-sender) ERR_NOT_PERMITTED)
    (var-set garden-closed-for-season closed-for-season)
    (ok closed-for-season)))

;; Read-only Functions

;; Get seed bank total
(define-read-only (get-seed-bank-total)
  (var-get seed-bank-total))

;; Get garden statistics
(define-read-only (get-garden-statistics)
  {
    seed-bank: (var-get seed-bank-total),
    closed: (var-get garden-closed-for-season),
    total-investments: (var-get total-seed-investments),
    total-distributed: (var-get total-harvest-distributed)
  })

;; Check gardener registration status
(define-read-only (check-gardener-registration (gardener principal))
  (is-gardener-registered gardener))

;; Get gardener seed contributions
(define-read-only (get-gardener-contributions (gardener principal))
  (default-to u0 (map-get? gardener-seed-contributions gardener)))

;; Get gardener harvest collections
(define-read-only (get-gardener-harvests (gardener principal))
  (default-to u0 (map-get? harvest-distributions gardener)))

;; Get head gardener
(define-read-only (get-head-gardener)
  HEAD_GARDENER)

;; Check if garden is closed
(define-read-only (is-garden-closed)
  (var-get garden-closed-for-season))