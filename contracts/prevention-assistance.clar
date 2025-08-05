;; Homeless Prevention Assistance Contract
;; Provides rental assistance and emergency aid to prevent evictions

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INSUFFICIENT-FUNDS (err u401))
(define-constant ERR-INVALID-AMOUNT (err u402))
(define-constant ERR-APPLICATION-NOT-FOUND (err u403))
(define-constant ERR-ALREADY-PROCESSED (err u404))
(define-constant ERR-INVALID-INCOME (err u405))

;; Data Variables
(define-data-var next-application-id uint u1)
(define-data-var total-fund-balance uint u0)
(define-data-var total-distributed uint u0)

;; Data Maps
(define-map assistance-applications
  { application-id: uint }
  {
    applicant-hash: (buff 32),
    household-size: uint,
    monthly-income: uint,
    rent-amount: uint,
    assistance-requested: uint,
    assistance-type: (string-ascii 50),
    urgency-level: uint,
    application-date: uint,
    case-worker: principal,
    status: (string-ascii 20),
    approved-amount: uint
  }
)

(define-map authorized-caseworkers
  { caseworker: principal }
  { authorized: bool }
)

(define-map assistance-payments
  { application-id: uint }
  {
    payment-amount: uint,
    payment-date: uint,
    recipient-type: (string-ascii 50),
    payment-method: (string-ascii 30),
    confirmation-hash: (buff 32)
  }
)

(define-map landlord-partnerships
  { landlord-hash: (buff 32) }
  {
    name: (string-ascii 100),
    properties-count: uint,
    cooperation-rating: uint,
    payment-preference: (string-ascii 30),
    active: bool
  }
)

;; Authorization Functions
(define-public (authorize-caseworker (caseworker principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-caseworkers { caseworker: caseworker } { authorized: true })
    (ok true)
  )
)

(define-private (is-authorized (caseworker principal))
  (default-to false (get authorized (map-get? authorized-caseworkers { caseworker: caseworker })))
)

;; Fund Management Functions
(define-public (deposit-funds (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (var-set total-fund-balance (+ (var-get total-fund-balance) amount))
    (ok true)
  )
)

(define-public (withdraw-funds (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= amount (var-get total-fund-balance)) ERR-INSUFFICIENT-FUNDS)
    (var-set total-fund-balance (- (var-get total-fund-balance) amount))
    (ok true)
  )
)

;; Application Management Functions
(define-public (submit-application
  (applicant-hash (buff 32))
  (household-size uint)
  (monthly-income uint)
  (rent-amount uint)
  (requested-amount uint)
  (assistance-type (string-ascii 50))
  (urgency uint)
)
  (let (
    (application-id (var-get next-application-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> household-size u0) ERR-NOT-AUTHORIZED)
    (asserts! (> requested-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= urgency u5) ERR-NOT-AUTHORIZED)

    ;; Income eligibility check (must be below 80% AMI equivalent)
    (asserts! (< monthly-income (* rent-amount u4)) ERR-INVALID-INCOME)

    (map-set assistance-applications
      { application-id: application-id }
      {
        applicant-hash: applicant-hash,
        household-size: household-size,
        monthly-income: monthly-income,
        rent-amount: rent-amount,
        assistance-requested: requested-amount,
        assistance-type: assistance-type,
        urgency-level: urgency,
        application-date: current-time,
        case-worker: tx-sender,
        status: "pending",
        approved-amount: u0
      }
    )

    (var-set next-application-id (+ application-id u1))
    (ok application-id)
  )
)

(define-public (process-application (application-id uint) (approved-amount uint) (approve bool))
  (let ((application (unwrap! (map-get? assistance-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application) "pending") ERR-ALREADY-PROCESSED)

    (if approve
      (begin
        (asserts! (<= approved-amount (get assistance-requested application)) ERR-INVALID-AMOUNT)
        (asserts! (<= approved-amount (var-get total-fund-balance)) ERR-INSUFFICIENT-FUNDS)
        (map-set assistance-applications
          { application-id: application-id }
          (merge application {
            status: "approved",
            approved-amount: approved-amount
          })
        )
        (ok true)
      )
      (begin
        (map-set assistance-applications
          { application-id: application-id }
          (merge application { status: "denied" })
        )
        (ok false)
      )
    )
  )
)

;; Payment Functions
(define-public (process-payment
  (application-id uint)
  (recipient-type (string-ascii 50))
  (payment-method (string-ascii 30))
  (confirmation-hash (buff 32))
)
  (let (
    (application (unwrap! (map-get? assistance-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    (payment-amount (get approved-amount application))
  )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application) "approved") ERR-NOT-AUTHORIZED)
    (asserts! (<= payment-amount (var-get total-fund-balance)) ERR-INSUFFICIENT-FUNDS)

    ;; Record payment
    (map-set assistance-payments
      { application-id: application-id }
      {
        payment-amount: payment-amount,
        payment-date: current-time,
        recipient-type: recipient-type,
        payment-method: payment-method,
        confirmation-hash: confirmation-hash
      }
    )

    ;; Update balances
    (var-set total-fund-balance (- (var-get total-fund-balance) payment-amount))
    (var-set total-distributed (+ (var-get total-distributed) payment-amount))

    ;; Update application status
    (map-set assistance-applications
      { application-id: application-id }
      (merge application { status: "paid" })
    )

    (ok true)
  )
)

;; Landlord Partnership Functions
(define-public (register-landlord
  (landlord-hash (buff 32))
  (name (string-ascii 100))
  (property-count uint)
  (payment-preference (string-ascii 30))
)
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (map-set landlord-partnerships
      { landlord-hash: landlord-hash }
      {
        name: name,
        properties-count: property-count,
        cooperation-rating: u5,
        payment-preference: payment-preference,
        active: true
      }
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-application-info (application-id uint))
  (map-get? assistance-applications { application-id: application-id })
)

(define-read-only (get-payment-info (application-id uint))
  (map-get? assistance-payments { application-id: application-id })
)

(define-read-only (get-fund-balance)
  (var-get total-fund-balance)
)

(define-read-only (get-total-distributed)
  (var-get total-distributed)
)

(define-read-only (get-landlord-info (landlord-hash (buff 32)))
  (map-get? landlord-partnerships { landlord-hash: landlord-hash })
)
