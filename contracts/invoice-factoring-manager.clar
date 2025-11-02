;; Invoice Factoring Manager
;; Decentralized invoice financing with tokenization and automated distribution

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invoice-not-found (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-invoice-not-listed (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant err-already-paid (err u106))
(define-constant err-invoice-expired (err u107))
(define-constant err-not-owner (err u108))
(define-constant err-already-listed (err u109))
(define-constant err-invalid-discount (err u110))
(define-constant err-no-investment (err u111))
(define-constant err-already-distributed (err u112))

;; Invoice status constants
(define-constant status-created u1)
(define-constant status-listed u2)
(define-constant status-funded u3)
(define-constant status-paid u4)
(define-constant status-distributed u5)
(define-constant status-defaulted u6)

;; Data Variables
(define-data-var invoice-counter uint u0)
(define-data-var total-invoices-tokenized uint u0)
(define-data-var total-volume-financed uint u0)
(define-data-var platform-fee-percentage uint u2) ;; 2% platform fee

;; Data Maps
(define-map invoices
  uint
  {
    seller: principal,
    debtor: (string-ascii 100),
    invoice-amount: uint,
    discount-rate: uint,
    due-block: uint,
    created-block: uint,
    status: uint,
    total-invested: uint,
    payment-received: uint,
    distributed: bool
  }
)

(define-map invoice-investors
  { invoice-id: uint, investor: principal }
  { amount-invested: uint, claimed: bool }
)

(define-map seller-invoices
  principal
  (list 100 uint)
)

(define-map investor-portfolio
  principal
  (list 100 uint)
)

(define-map invoice-investor-list
  uint
  (list 50 principal)
)

;; Read-only functions

(define-read-only (get-invoice (invoice-id uint))
  (map-get? invoices invoice-id)
)

(define-read-only (get-investment (invoice-id uint) (investor principal))
  (map-get? invoice-investors { invoice-id: invoice-id, investor: investor })
)

(define-read-only (get-invoice-count)
  (ok (var-get invoice-counter))
)

(define-read-only (get-total-volume)
  (ok (var-get total-volume-financed))
)

(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (calculate-discounted-amount (invoice-amount uint) (discount-rate uint))
  (let
    (
      (discount (/ (* invoice-amount discount-rate) u100))
    )
    (ok (- invoice-amount discount))
  )
)

(define-read-only (calculate-return-amount (invoice-amount uint) (invested-amount uint) (total-invested uint))
  (if (> total-invested u0)
    (ok (/ (* invoice-amount invested-amount) total-invested))
    (ok u0)
  )
)

(define-read-only (is-invoice-active (invoice-id uint))
  (match (map-get? invoices invoice-id)
    invoice
      (and
        (is-eq (get status invoice) status-listed)
        (<= stacks-block-height (get due-block invoice))
      )
    false
  )
)

(define-read-only (get-seller-invoices (seller principal))
  (default-to (list) (map-get? seller-invoices seller))
)

(define-read-only (get-investor-portfolio (investor principal))
  (default-to (list) (map-get? investor-portfolio investor))
)

;; Public functions

(define-public (tokenize-invoice
    (debtor (string-ascii 100))
    (invoice-amount uint)
    (due-blocks uint)
  )
  (let
    (
      (invoice-id (+ (var-get invoice-counter) u1))
      (due-block (+ stacks-block-height due-blocks))
    )
    (asserts! (> invoice-amount u0) err-invalid-amount)
    (asserts! (> due-blocks u0) err-invalid-amount)
    (map-set invoices invoice-id {
      seller: tx-sender,
      debtor: debtor,
      invoice-amount: invoice-amount,
      discount-rate: u0,
      due-block: due-block,
      created-block: stacks-block-height,
      status: status-created,
      total-invested: u0,
      payment-received: u0,
      distributed: false
    })
    (map-set seller-invoices tx-sender
      (unwrap-panic (as-max-len? (append (get-seller-invoices tx-sender) invoice-id) u100))
    )
    (var-set invoice-counter invoice-id)
    (var-set total-invoices-tokenized (+ (var-get total-invoices-tokenized) u1))
    (ok invoice-id)
  )
)

(define-public (list-invoice (invoice-id uint) (discount-rate uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
    )
    (asserts! (is-eq (get seller invoice) tx-sender) err-not-owner)
    (asserts! (is-eq (get status invoice) status-created) err-already-listed)
    (asserts! (and (> discount-rate u0) (<= discount-rate u50)) err-invalid-discount)
    (asserts! (> (get due-block invoice) stacks-block-height) err-invoice-expired)
    (map-set invoices invoice-id
      (merge invoice { status: status-listed, discount-rate: discount-rate })
    )
    (ok true)
  )
)

(define-public (purchase-invoice (invoice-id uint) (investment-amount uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
      (existing-investment (default-to { amount-invested: u0, claimed: false }
        (map-get? invoice-investors { invoice-id: invoice-id, investor: tx-sender })))
      (new-total-invested (+ (get total-invested invoice) investment-amount))
      (current-investors (default-to (list) (map-get? invoice-investor-list invoice-id)))
    )
    (asserts! (is-invoice-active invoice-id) err-invoice-not-listed)
    (asserts! (> investment-amount u0) err-invalid-amount)
    (asserts! (<= new-total-invested (get invoice-amount invoice)) err-invalid-amount)
    
    ;; Record investment
    (map-set invoice-investors
      { invoice-id: invoice-id, investor: tx-sender }
      { 
        amount-invested: (+ (get amount-invested existing-investment) investment-amount),
        claimed: false
      }
    )
    
    ;; Add investor to list if not already present
    (if (is-eq (get amount-invested existing-investment) u0)
      (map-set invoice-investor-list invoice-id
        (unwrap-panic (as-max-len? (append current-investors tx-sender) u50))
      )
      true
    )
    
    ;; Update invoice
    (map-set invoices invoice-id
      (merge invoice { 
        total-invested: new-total-invested,
        status: (if (is-eq new-total-invested (get invoice-amount invoice)) status-funded status-listed)
      })
    )
    
    ;; Update investor portfolio
    (let
      (
        (portfolio (get-investor-portfolio tx-sender))
      )
      (if (is-some (index-of portfolio invoice-id))
        true
        (map-set investor-portfolio tx-sender
          (unwrap-panic (as-max-len? (append portfolio invoice-id) u100))
        )
      )
    )
    
    ;; Update volume if fully funded
    (if (is-eq new-total-invested (get invoice-amount invoice))
      (var-set total-volume-financed (+ (var-get total-volume-financed) (get invoice-amount invoice)))
      true
    )
    
    (ok true)
  )
)

(define-public (record-payment (invoice-id uint) (payment-amount uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
    )
    (asserts! (is-eq (get seller invoice) tx-sender) err-not-authorized)
    (asserts! (or (is-eq (get status invoice) status-funded) (is-eq (get status invoice) status-listed)) err-already-paid)
    (asserts! (>= payment-amount (get invoice-amount invoice)) err-insufficient-payment)
    (map-set invoices invoice-id
      (merge invoice { 
        status: status-paid,
        payment-received: payment-amount
      })
    )
    (ok true)
  )
)

(define-public (distribute-returns (invoice-id uint) (investor principal))
  (let
    (
      (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
      (investment (unwrap! (map-get? invoice-investors { invoice-id: invoice-id, investor: investor }) err-no-investment))
    )
    (asserts! (is-eq (get status invoice) status-paid) err-invoice-not-listed)
    (asserts! (not (get claimed investment)) err-already-distributed)
    (asserts! (> (get total-invested invoice) u0) err-no-investment)
    
    (let
      (
        (investor-share (/ (* (get payment-received invoice) (get amount-invested investment)) (get total-invested invoice)))
        (platform-fee (/ (* investor-share (var-get platform-fee-percentage)) u100))
        (net-return (- investor-share platform-fee))
      )
      ;; Mark as claimed
      (map-set invoice-investors
        { invoice-id: invoice-id, investor: investor }
        (merge investment { claimed: true })
      )
      (ok net-return)
    )
  )
)

(define-public (mark-defaulted (invoice-id uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> stacks-block-height (get due-block invoice)) err-invoice-not-listed)
    (asserts! (not (is-eq (get status invoice) status-paid)) err-already-paid)
    (map-set invoices invoice-id
      (merge invoice { status: status-defaulted })
    )
    (ok true)
  )
)

(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u10) err-invalid-amount)
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

(define-public (complete-distribution (invoice-id uint))
  (let
    (
      (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
    )
    (asserts! (is-eq (get seller invoice) tx-sender) err-not-authorized)
    (asserts! (is-eq (get status invoice) status-paid) err-invoice-not-listed)
    (asserts! (not (get distributed invoice)) err-already-distributed)
    (map-set invoices invoice-id
      (merge invoice { status: status-distributed, distributed: true })
    )
    (ok true)
  )
)

;; title: invoice-factoring-manager
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

