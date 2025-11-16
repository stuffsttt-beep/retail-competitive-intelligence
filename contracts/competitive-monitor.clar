
;; Retail Competitive Intelligence Platform
;; Monitors competitor tracking, pricing analysis, assortment comparison, and strategic insights

(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-COMPETITOR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-PRICE (err u103))
(define-constant ERR-DUPLICATE-ENTRY (err u104))

(define-data-var competitor-counter uint u0)
(define-data-var analysis-counter uint u0)
(define-data-var platform-admin principal tx-sender)

(define-map competitors
  { competitor-id: uint }
  {
    company-name: (string-ascii 128),
    location: (string-ascii 256),
    market-segment: (string-ascii 64),
    registrant: principal
  }
)

(define-map pricing-data
  { competitor-id: uint, product-id: uint }
  {
    product-name: (string-ascii 128),
    price: uint,
    trend: (string-ascii 16)
  }
)

(define-map assortment-tracking
  { competitor-id: uint, category-id: uint }
  {
    category-name: (string-ascii 64),
    total-skus: uint,
    exclusive-items: uint,
    bestsellers-count: uint
  }
)

(define-map competitive-analysis
  { analysis-id: uint }
  {
    competitor-id: uint,
    analyst: principal,
    market-position: (string-ascii 32),
    strength-score: uint,
    weakness-score: uint
  }
)

(define-public (register-competitor (name (string-ascii 128)) (location (string-ascii 256)) (segment (string-ascii 64)))
  (let ((new-id (+ (var-get competitor-counter) u1)))
    (begin
      (map-set competitors
        { competitor-id: new-id }
        {
          company-name: name,
          location: location,
          market-segment: segment,
          registrant: tx-sender
        }
      )
      (var-set competitor-counter new-id)
      (ok new-id)
    )
  )
)

(define-public (track-pricing (competitor-id uint) (product-id uint) (product-name (string-ascii 128)) (price uint) (trend (string-ascii 16)))
  (match (map-get? competitors { competitor-id: competitor-id })
    competitor
    (begin
      (map-set pricing-data
        { competitor-id: competitor-id, product-id: product-id }
        {
          product-name: product-name,
          price: price,
          trend: trend
        }
      )
      (ok true)
    )
    ERR-COMPETITOR-NOT-FOUND
  )
)

(define-public (record-assortment (competitor-id uint) (category-id uint) (category-name (string-ascii 64)) (skus uint) (exclusive uint) (bestsellers uint))
  (match (map-get? competitors { competitor-id: competitor-id })
    competitor
    (begin
      (map-set assortment-tracking
        { competitor-id: competitor-id, category-id: category-id }
        {
          category-name: category-name,
          total-skus: skus,
          exclusive-items: exclusive,
          bestsellers-count: bestsellers
        }
      )
      (ok true)
    )
    ERR-COMPETITOR-NOT-FOUND
  )
)

(define-public (create-strategic-analysis (competitor-id uint) (position (string-ascii 32)) (strength uint) (weakness uint))
  (match (map-get? competitors { competitor-id: competitor-id })
    competitor
    (let ((new-analysis-id (+ (var-get analysis-counter) u1)))
      (begin
        (map-set competitive-analysis
          { analysis-id: new-analysis-id }
          {
            competitor-id: competitor-id,
            analyst: tx-sender,
            market-position: position,
            strength-score: strength,
            weakness-score: weakness
          }
        )
        (var-set analysis-counter new-analysis-id)
        (ok new-analysis-id)
      )
    )
    ERR-COMPETITOR-NOT-FOUND
  )
)

(define-public (update-pricing-trend (competitor-id uint) (product-id uint) (new-price uint) (new-trend (string-ascii 16)))
  (match (map-get? pricing-data { competitor-id: competitor-id, product-id: product-id })
    pricing
    (begin
      (map-set pricing-data
        { competitor-id: competitor-id, product-id: product-id }
        (merge pricing { price: new-price, trend: new-trend })
      )
      (ok true)
    )
    ERR-COMPETITOR-NOT-FOUND
  )
)

(define-read-only (get-competitor-info (competitor-id uint))
  (map-get? competitors { competitor-id: competitor-id })
)

(define-read-only (get-pricing-data (competitor-id uint) (product-id uint))
  (map-get? pricing-data { competitor-id: competitor-id, product-id: product-id })
)

(define-read-only (get-assortment-info (competitor-id uint) (category-id uint))
  (map-get? assortment-tracking { competitor-id: competitor-id, category-id: category-id })
)

(define-read-only (get-analysis (analysis-id uint))
  (map-get? competitive-analysis { analysis-id: analysis-id })
)

(define-read-only (get-total-competitors)
  (var-get competitor-counter)
)

(define-read-only (get-total-analyses)
  (var-get analysis-counter)
)

