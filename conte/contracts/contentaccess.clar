;; Content Access Manager - Production Ready
;; Manages content access and subscription tiers

(define-constant ERR-UNAUTHORIZED u1)
(define-constant ERR-NO-ACCESS u2)
(define-constant ERR-INVALID-TIER u3)
(define-constant ERR-TRANSFER-FAILED u4)

(define-data-var contract-owner principal tx-sender)
(define-data-var content-counter uint u0)

(define-constant TIER-ONE-PRICE u10000000)
(define-constant TIER-TWO-PRICE u25000000)
(define-constant TIER-THREE-PRICE u75000000)

(define-map content uint {
  creator: principal,
  title: (string-ascii 128),
  required-tier: uint,
  created-at: uint
})

(define-map subscriptions principal {
  tier: uint,
  expiration: uint,
  subscribed-at: uint
})

;; Create content
(define-public (create-content (title (string-ascii 128)) (required-tier uint))
  (let ((content-id (var-get content-counter)))
    (begin
      (asserts! (or (is-eq required-tier u1) (or (is-eq required-tier u2) (is-eq required-tier u3))) (err ERR-INVALID-TIER))
      (map-set content content-id {
        creator: tx-sender,
        title: title,
        required-tier: required-tier,
        created-at: stacks-block-height
      })
      (var-set content-counter (+ content-id u1))
      (ok content-id))))

;; Subscribe to tier
(define-public (subscribe (tier uint))
  (let ((price (if (is-eq tier u1) TIER-ONE-PRICE (if (is-eq tier u2) TIER-TWO-PRICE (if (is-eq tier u3) TIER-THREE-PRICE u0))))
        (duration (if (is-eq tier u1) u26280 (if (is-eq tier u2) u26280 (if (is-eq tier u3) u26280 u0))))
        (expiration (+ stacks-block-height duration)))
    (begin
      (asserts! (> price u0) (err ERR-INVALID-TIER))
      (try! (stx-transfer? price tx-sender (as-contract tx-sender)))
      (map-set subscriptions tx-sender {
        tier: tier,
        expiration: expiration,
        subscribed-at: stacks-block-height
      })
      (ok true))))

;; Check content access
(define-read-only (can-access (user principal) (content-id uint))
  (let ((content-data (map-get? content content-id))
        (subscription (map-get? subscriptions user)))
    (if (is-some content-data)
        (let ((c (unwrap! content-data false)))
          (if (is-some subscription)
              (let ((s (unwrap! subscription false)))
                (if (>= (get expiration s) stacks-block-height)
                    (>= (get tier s) (get required-tier c))
                    false))
              false))
        false)))

;; Get subscription
(define-read-only (get-subscription (user principal))
  (map-get? subscriptions user))

;; Get content
(define-read-only (get-content (content-id uint))
  (map-get? content content-id))

;; Cancel subscription
(define-public (cancel-subscription)
  (begin
    (asserts! (is-some (map-get? subscriptions tx-sender)) (err ERR-NO-ACCESS))
    (map-delete subscriptions tx-sender)
    (ok true)))

;; Transfer ownership
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR-UNAUTHORIZED))
    (var-set contract-owner new-owner)
    (ok true)))

;; Get owner
(define-read-only (get-owner)
  (var-get contract-owner))
