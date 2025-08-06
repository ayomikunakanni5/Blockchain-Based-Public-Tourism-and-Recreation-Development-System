;; Tourism Business Licensing Contract
;; Issues and manages licenses for tourism businesses

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-LICENSE-EXPIRED (err u106))

;; Data Variables
(define-data-var next-license-id uint u1)
(define-data-var license-fee uint u1000)

;; Data Maps
(define-map licenses
  { license-id: uint }
  {
    business-owner: principal,
    business-type: (string-ascii 50),
    business-name: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    active: bool,
    renewal-count: uint,
    compliance-score: uint
  }
)

(define-map business-types
  { type-name: (string-ascii 50) }
  {
    fee-multiplier: uint,
    required-docs: (string-ascii 200),
    min-compliance-score: uint,
    active: bool
  }
)

(define-map license-renewals
  { license-id: uint, renewal-id: uint }
  {
    renewal-date: uint,
    new-expiry: uint,
    fee-paid: uint,
    approved-by: principal
  }
)

(define-map compliance-records
  { license-id: uint, record-id: uint }
  {
    inspection-date: uint,
    score: uint,
    notes: (string-ascii 500),
    inspector: principal
  }
)

;; Authorization check
(define-private (is-authorized (user principal))
  (or (is-eq user CONTRACT-OWNER) (is-eq user tx-sender))
)

;; Initialize business types
(define-public (add-business-type (type-name (string-ascii 50)) (fee-multiplier uint) (required-docs (string-ascii 200)) (min-compliance uint))
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> fee-multiplier u0) ERR-INVALID-INPUT)
    (asserts! (<= min-compliance u100) ERR-INVALID-INPUT)

    (map-set business-types
      { type-name: type-name }
      {
        fee-multiplier: fee-multiplier,
        required-docs: required-docs,
        min-compliance-score: min-compliance,
        active: true
      }
    )
    (ok true)
  )
)

;; Issue new license
(define-public (issue-license (business-owner principal) (business-type (string-ascii 50)) (business-name (string-ascii 100)) (duration uint))
  (let ((license-id (var-get next-license-id))
        (type-info (unwrap! (map-get? business-types { type-name: business-type }) ERR-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get active type-info) ERR-INVALID-INPUT)
    (asserts! (> duration u0) ERR-INVALID-INPUT)

    (map-set licenses
      { license-id: license-id }
      {
        business-owner: business-owner,
        business-type: business-type,
        business-name: business-name,
        issue-date: block-height,
        expiry-date: (+ block-height duration),
        active: true,
        renewal-count: u0,
        compliance-score: u100
      }
    )

    (var-set next-license-id (+ license-id u1))
    (ok license-id)
  )
)

;; Renew license
(define-public (renew-license (license-id uint) (duration uint))
  (let ((license (unwrap! (map-get? licenses { license-id: license-id }) ERR-NOT-FOUND))
        (type-info (unwrap! (map-get? business-types { type-name: (get business-type license) }) ERR-NOT-FOUND)))
    (asserts! (or (is-authorized tx-sender) (is-eq tx-sender (get business-owner license))) ERR-NOT-AUTHORIZED)
    (asserts! (get active license) ERR-INVALID-INPUT)
    (asserts! (>= (get compliance-score license) (get min-compliance-score type-info)) ERR-INVALID-INPUT)
    (asserts! (> duration u0) ERR-INVALID-INPUT)

    (let ((new-expiry (+ block-height duration))
          (renewal-count (get renewal-count license)))

      ;; Record renewal
      (map-set license-renewals
        { license-id: license-id, renewal-id: renewal-count }
        {
          renewal-date: block-height,
          new-expiry: new-expiry,
          fee-paid: (* (var-get license-fee) (get fee-multiplier type-info)),
          approved-by: tx-sender
        }
      )

      ;; Update license
      (map-set licenses
        { license-id: license-id }
        (merge license {
          expiry-date: new-expiry,
          renewal-count: (+ renewal-count u1)
        })
      )
      (ok true)
    )
  )
)

;; Record compliance inspection
(define-public (record-compliance (license-id uint) (score uint) (notes (string-ascii 500)))
  (let ((license (unwrap! (map-get? licenses { license-id: license-id }) ERR-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= score u100) ERR-INVALID-INPUT)

    ;; Record inspection
    (map-set compliance-records
      { license-id: license-id, record-id: (get renewal-count license) }
      {
        inspection-date: block-height,
        score: score,
        notes: notes,
        inspector: tx-sender
      }
    )

    ;; Update license compliance score
    (map-set licenses
      { license-id: license-id }
      (merge license { compliance-score: score })
    )

    ;; Suspend license if score too low
    (let ((type-info (unwrap! (map-get? business-types { type-name: (get business-type license) }) ERR-NOT-FOUND)))
      (if (< score (get min-compliance-score type-info))
        (map-set licenses
          { license-id: license-id }
          (merge license { active: false })
        )
        true
      )
    )
    (ok true)
  )
)

;; Suspend license
(define-public (suspend-license (license-id uint))
  (let ((license (unwrap! (map-get? licenses { license-id: license-id }) ERR-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)

    (map-set licenses
      { license-id: license-id }
      (merge license { active: false })
    )
    (ok true)
  )
)

;; Reactivate license
(define-public (reactivate-license (license-id uint))
  (let ((license (unwrap! (map-get? licenses { license-id: license-id }) ERR-NOT-FOUND))
        (type-info (unwrap! (map-get? business-types { type-name: (get business-type license) }) ERR-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= (get compliance-score license) (get min-compliance-score type-info)) ERR-INVALID-INPUT)
    (asserts! (> (get expiry-date license) block-height) ERR-LICENSE-EXPIRED)

    (map-set licenses
      { license-id: license-id }
      (merge license { active: true })
    )
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-license (license-id uint))
  (map-get? licenses { license-id: license-id })
)

(define-read-only (get-business-type (type-name (string-ascii 50)))
  (map-get? business-types { type-name: type-name })
)

(define-read-only (get-license-renewal (license-id uint) (renewal-id uint))
  (map-get? license-renewals { license-id: license-id, renewal-id: renewal-id })
)

(define-read-only (get-compliance-record (license-id uint) (record-id uint))
  (map-get? compliance-records { license-id: license-id, record-id: record-id })
)

(define-read-only (is-license-valid (license-id uint))
  (match (map-get? licenses { license-id: license-id })
    license (and
      (get active license)
      (> (get expiry-date license) block-height)
    )
    false
  )
)

(define-read-only (get-license-status (license-id uint))
  (match (map-get? licenses { license-id: license-id })
    license (if (get active license)
      (if (> (get expiry-date license) block-height)
        "active"
        "expired"
      )
      "suspended"
    )
    "not-found"
  )
)
