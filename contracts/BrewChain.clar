;; BrewChain: Craft Brewing and Beer Production Reward System
;; Version: 1.0.0

;; Constants
(define-constant BREWERY_CAPACITY u2400000)
(define-constant BASE_BREWING_REWARD u28)
(define-constant RECIPE_BONUS u12)
(define-constant MAX_BREWER_LEVEL u15)
(define-constant ERR_INVALID_BREWING_ACTIVITY u1)
(define-constant ERR_NO_BREWING_TOKENS u2)
(define-constant ERR_BREWERY_CAPACITY_EXCEEDED u3)
(define-constant BLOCKS_PER_BREWING_SEASON u2016)
(define-constant FERMENTATION_MULTIPLIER u6)
(define-constant MIN_FERMENTATION_PERIOD u1008)
(define-constant EARLY_BREWING_PENALTY u20)

;; Data Variables
(define-data-var total-brewing-tokens-distributed uint u0)
(define-data-var total-brewing-activities uint u0)
(define-data-var brewery-master principal tx-sender)

;; Data Maps
(define-map brewer-activities principal uint)
(define-map brewer-brewing-tokens principal uint)
(define-map brewing-activity-start-time principal uint)
(define-map brewer-recipe-level principal uint)
(define-map brewer-last-activity principal uint)
(define-map brewer-fermenting-batch principal uint)
(define-map brewer-fermentation-start-block principal uint)
(define-map brewing-recipe-complexity principal uint)
(define-map brewer-specialty-count principal uint)

;; Public Functions
(define-public (start-brewing-batch (recipe-complexity uint) (batch-size uint))
  (let
    (
      (brewer tx-sender)
    )
    (asserts! (and (> recipe-complexity u0) (> batch-size u0)) (err ERR_INVALID_BREWING_ACTIVITY))
    (map-set brewing-activity-start-time brewer burn-block-height)
    (map-set brewing-recipe-complexity brewer recipe-complexity)
    (ok true)
  ))

(define-public (complete-brewing-batch (recipe-complexity uint) (quality-score uint))
  (let
    (
      (brewer tx-sender)
      (start-block (default-to u0 (map-get? brewing-activity-start-time brewer)))
      (blocks-brewing (- burn-block-height start-block))
      (last-activity-block (default-to u0 (map-get? brewer-last-activity brewer)))
      (recipe-level (default-to u0 (map-get? brewer-recipe-level brewer)))
      (capped-recipe (if (<= recipe-level MAX_BREWER_LEVEL) recipe-level MAX_BREWER_LEVEL))
      (quality-bonus (/ (* quality-score u5) u100))
      (brewing-reward (+ BASE_BREWING_REWARD (* capped-recipe RECIPE_BONUS) quality-bonus))
    )
    (asserts! (and (> start-block u0) (>= blocks-brewing recipe-complexity) (<= quality-score u100)) (err ERR_INVALID_BREWING_ACTIVITY))
    
    (map-set brewer-activities brewer (+ (default-to u0 (map-get? brewer-activities brewer)) u1))
    (map-set brewer-brewing-tokens brewer (+ (default-to u0 (map-get? brewer-brewing-tokens brewer)) brewing-reward))
    
    (if (< (- burn-block-height last-activity-block) BLOCKS_PER_BREWING_SEASON)
      (map-set brewer-recipe-level brewer (+ recipe-level u1))
      (map-set brewer-recipe-level brewer u1)
    )
    
    (if (>= quality-score u85)
      (map-set brewer-specialty-count brewer (+ (default-to u0 (map-get? brewer-specialty-count brewer)) u1))
      true
    )
    
    (map-set brewer-last-activity brewer burn-block-height)
    (var-set total-brewing-activities (+ (var-get total-brewing-activities) u1))
    (var-set total-brewing-tokens-distributed (+ (var-get total-brewing-tokens-distributed) brewing-reward))
    
    (asserts! (<= (var-get total-brewing-tokens-distributed) BREWERY_CAPACITY) (err ERR_BREWERY_CAPACITY_EXCEEDED))
    (ok brewing-reward)
  ))

(define-public (claim-brewing-rewards)
  (let
    (
      (brewer tx-sender)
      (token-balance (default-to u0 (map-get? brewer-brewing-tokens brewer)))
    )
    (asserts! (> token-balance u0) (err ERR_NO_BREWING_TOKENS))
    (map-set brewer-brewing-tokens brewer u0)
    (ok token-balance)
  ))

;; Fermentation Features
(define-public (start-fermentation (batch-amount uint))
  (let
    (
      (brewer tx-sender)
    )
    (asserts! (> batch-amount u0) (err ERR_INVALID_BREWING_ACTIVITY))
    (asserts! (>= (var-get total-brewing-tokens-distributed) batch-amount) (err ERR_BREWERY_CAPACITY_EXCEEDED))
    
    (map-set brewer-fermenting-batch brewer batch-amount)
    (map-set brewer-fermentation-start-block brewer burn-block-height)
    (var-set total-brewing-tokens-distributed (- (var-get total-brewing-tokens-distributed) batch-amount))
    (ok batch-amount)
  ))

(define-public (complete-fermentation)
  (let
    (
      (brewer tx-sender)
      (fermenting-amount (default-to u0 (map-get? brewer-fermenting-batch brewer)))
      (fermentation-start-block (default-to u0 (map-get? brewer-fermentation-start-block brewer)))
      (blocks-fermenting (- burn-block-height fermentation-start-block))
      (penalty (if (< blocks-fermenting MIN_FERMENTATION_PERIOD) (/ (* fermenting-amount EARLY_BREWING_PENALTY) u100) u0))
      (fermentation-bonus (if (>= blocks-fermenting MIN_FERMENTATION_PERIOD) (/ (* fermenting-amount FERMENTATION_MULTIPLIER) u100) u0))
      (final-amount (+ (- fermenting-amount penalty) fermentation-bonus))
    )
    (asserts! (> fermenting-amount u0) (err ERR_NO_BREWING_TOKENS))
    
    (map-set brewer-fermenting-batch brewer u0)
    (map-set brewer-fermentation-start-block brewer u0)
    (var-set total-brewing-tokens-distributed (+ (var-get total-brewing-tokens-distributed) final-amount))
    (ok final-amount)
  ))

(define-public (create-specialty-brew (recipe-name (string-utf8 64)) (ingredients-cost uint))
  (let
    (
      (brewer tx-sender)
      (recipe-level (default-to u0 (map-get? brewer-recipe-level brewer)))
      (specialty-count (default-to u0 (map-get? brewer-specialty-count brewer)))
      (specialty-bonus (+ BASE_BREWING_REWARD (* specialty-count u10)))
    )
    (asserts! (and (> (len recipe-name) u0) (>= recipe-level u5)) (err ERR_INVALID_BREWING_ACTIVITY))
    (asserts! (>= (var-get total-brewing-tokens-distributed) ingredients-cost) (err ERR_BREWERY_CAPACITY_EXCEEDED))
    
    (map-set brewer-brewing-tokens brewer (+ (default-to u0 (map-get? brewer-brewing-tokens brewer)) specialty-bonus))
    (var-set total-brewing-tokens-distributed (+ (var-get total-brewing-tokens-distributed) specialty-bonus))
    
    (ok specialty-bonus)
  ))

;; Read-Only Functions
(define-read-only (get-brewing-activity-count (user principal))
  (default-to u0 (map-get? brewer-activities user)))

(define-read-only (get-brewing-token-balance (user principal))
  (default-to u0 (map-get? brewer-brewing-tokens user)))

(define-read-only (get-recipe-level (user principal))
  (default-to u0 (map-get? brewer-recipe-level user)))

(define-read-only (get-specialty-count (user principal))
  (default-to u0 (map-get? brewer-specialty-count user)))

(define-read-only (get-fermenting-batch (user principal))
  (default-to u0 (map-get? brewer-fermenting-batch user)))

(define-read-only (get-brewery-stats)
  {
    total-brewing-activities: (var-get total-brewing-activities),
    total-brewing-tokens-distributed: (var-get total-brewing-tokens-distributed),
    brewery-capacity: BREWERY_CAPACITY
  })

(define-read-only (calculate-brewing-reward (recipe-level uint) (quality-score uint))
  (let
    (
      (capped-recipe (if (<= recipe-level MAX_BREWER_LEVEL) recipe-level MAX_BREWER_LEVEL))
      (quality-bonus (/ (* quality-score u5) u100))
    )
    (+ BASE_BREWING_REWARD (* capped-recipe RECIPE_BONUS) quality-bonus)
  ))

;; Private Functions
(define-private (is-brewery-master)
  (is-eq tx-sender (var-get brewery-master)))

(define-private (validate-brewing-parameters (recipe-complexity uint) (quality-score uint))
  (and (> recipe-complexity u0) (<= quality-score u100)))