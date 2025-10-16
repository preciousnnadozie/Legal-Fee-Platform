;; Legal Practice Management & Automated Billing Platform Smart Contract
;; A blockchain-based system for comprehensive legal practice operations including
;; client management, attorney profiles, case tracking, automated time billing,
;; invoice generation, payment processing with platform fees, and retainer accounts.
;; Enables transparent and immutable legal service delivery and financial transactions.

;; Contract administrator principal
(define-constant contract-owner tx-sender)

;; Authorization error codes
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-NOT-CONTRACT-OWNER (err u101))

;; Entity lookup error codes
(define-constant ERR-CLIENT-NOT-FOUND (err u200))
(define-constant ERR-CLIENT-EXISTS (err u201))
(define-constant ERR-CLIENT-DISABLED (err u202))
(define-constant ERR-ATTORNEY-NOT-FOUND (err u203))
(define-constant ERR-ATTORNEY-EXISTS (err u204))
(define-constant ERR-ATTORNEY-DISABLED (err u205))
(define-constant ERR-CASE-NOT-FOUND (err u206))
(define-constant ERR-CASE-EXISTS (err u207))
(define-constant ERR-CASE-CLOSED (err u208))

;; Financial transaction error codes
(define-constant ERR-INVALID-AMOUNT (err u300))
(define-constant ERR-INVALID-RATE (err u301))
(define-constant ERR-PAYMENT-INSUFFICIENT (err u302))
(define-constant ERR-INVOICE-NOT-FOUND (err u303))
(define-constant ERR-INVOICE-PAID (err u304))
(define-constant ERR-INVOICE-CANCELLED (err u305))
(define-constant ERR-PAYMENT-OVERDUE (err u306))
(define-constant ERR-INVALID-FEE (err u307))
(define-constant ERR-INVALID-RETAINER (err u308))
(define-constant ERR-INSUFFICIENT-BALANCE (err u309))

;; Time tracking error codes
(define-constant ERR-TIME-ENTRY-NOT-FOUND (err u400))
(define-constant ERR-INVALID-TIME-ENTRY (err u401))
(define-constant ERR-ALREADY-INVOICED (err u402))
(define-constant ERR-INVALID-BILLABLE-FLAG (err u403))

;; Input validation error codes
(define-constant ERR-INVALID-EMAIL (err u500))
(define-constant ERR-INVALID-NAME (err u501))
(define-constant ERR-INVALID-SPECIALIZATION (err u502))
(define-constant ERR-INVALID-TITLE (err u503))
(define-constant ERR-INVALID-DESCRIPTION (err u504))
(define-constant ERR-INVALID-STATUS (err u505))
(define-constant ERR-INVALID-DUE-DATE (err u506))
(define-constant ERR-INVALID-PRINCIPAL (err u507))
(define-constant ERR-MISSING-FIELD (err u508))

;; Business rule constants for billing rates
(define-constant min-hourly-rate u50)
(define-constant max-hourly-rate u10000)
(define-constant min-billable-minutes u1)
(define-constant max-daily-minutes u1440)
(define-constant default-platform-fee u5)
(define-constant max-platform-fee u20)

;; Calculation constants
(define-constant minutes-per-hour u60)
(define-constant percent-basis u100)
(define-constant precision-multiplier u100)
(define-constant time-rate-divisor u6000)

;; Global state counters for entity IDs
(define-data-var next-client-id uint u1)
(define-data-var next-attorney-id uint u1)
(define-data-var next-time-id uint u1)
(define-data-var next-invoice-id uint u1)
(define-data-var next-case-id uint u1)
(define-data-var next-payment-id uint u1)
(define-data-var platform-fee-rate uint default-platform-fee)

;; Client account data structure
(define-map clients 
    uint 
    {
        name: (string-ascii 100),
        address: principal,
        is-active: bool,
        registered-at: uint,
        balance: uint
    }
)

;; Attorney profile data structure
(define-map attorneys 
    uint 
    {
        name: (string-ascii 100),
        address: principal,
        hourly-rate: uint,
        specialization: (string-ascii 50),
        is-active: bool,
        registered-at: uint,
        total-earnings: uint
    }
)

;; Legal case data structure
(define-map cases
    uint
    {
        client-id: uint,
        attorney-id: uint,
        title: (string-ascii 200),
        description: (string-ascii 500),
        status: (string-ascii 20),
        created-at: uint,
        updated-at: uint,
        total-billed: uint
    }
)

;; Time entry data structure for billing
(define-map time-entries 
    uint 
    {
        case-id: uint,
        attorney-id: uint,
        client-id: uint,
        description: (string-ascii 500),
        minutes: uint,
        rate-used: uint,
        amount: uint,
        recorded-at: uint,
        is-billable: bool,
        is-invoiced: bool
    }
)

;; Invoice data structure
(define-map invoices 
    uint 
    {
        client-id: uint,
        attorney-id: uint,
        case-id: uint,
        total-amount: uint,
        paid-amount: uint,
        status: (string-ascii 20),
        due-at: uint,
        created-at: uint,
        paid-at: (optional uint)
    }
)

;; Payment transaction data structure
(define-map payments
    uint
    {
        invoice-id: uint,
        client-id: uint,
        attorney-id: uint,
        amount: uint,
        platform-fee: uint,
        attorney-net: uint,
        processed-at: uint
    }
)

;; Client-attorney relationship with retainer
(define-map retainer-accounts
    { client-id: uint, attorney-id: uint }
    {
        initial-amount: uint,
        current-balance: uint,
        is-active: bool,
        created-at: uint
    }
)

;; Retrieve client information by ID
(define-read-only (get-client (client-id uint))
    (map-get? clients client-id)
)

;; Retrieve attorney information by ID
(define-read-only (get-attorney (attorney-id uint))
    (map-get? attorneys attorney-id)
)

;; Retrieve case information by ID
(define-read-only (get-case (case-id uint))
    (map-get? cases case-id)
)

;; Retrieve time entry information by ID
(define-read-only (get-time-entry (entry-id uint))
    (map-get? time-entries entry-id)
)

;; Retrieve invoice information by ID
(define-read-only (get-invoice (invoice-id uint))
    (map-get? invoices invoice-id)
)

;; Get current platform fee percentage
(define-read-only (get-platform-fee)
    (var-get platform-fee-rate)
)

;; Calculate billable amount from minutes and hourly rate
;; Uses precision multiplier for accurate decimal calculations
(define-read-only (calculate-bill-amount (work-minutes uint) (rate uint))
    (let ((minutes-with-precision (* work-minutes precision-multiplier)))
        (/ (* minutes-with-precision rate) time-rate-divisor)
    )
)

;; Retrieve retainer account details
(define-read-only (get-retainer (client-id uint) (attorney-id uint))
    (map-get? retainer-accounts { 
        client-id: client-id, 
        attorney-id: attorney-id 
    })
)

;; Check if client account is active
(define-read-only (is-client-active (client-id uint))
    (match (get-client client-id)
        client-data (get is-active client-data)
        false
    )
)

;; Check if attorney account is active
(define-read-only (is-attorney-active (attorney-id uint))
    (match (get-attorney attorney-id)
        attorney-data (get is-active attorney-data)
        false
    )
)

;; Retrieve payment transaction details
(define-read-only (get-payment (payment-id uint))
    (map-get? payments payment-id)
)

;; Get comprehensive system statistics
(define-read-only (get-stats)
    {
        total-clients: (- (var-get next-client-id) u1),
        total-attorneys: (- (var-get next-attorney-id) u1),
        total-cases: (- (var-get next-case-id) u1),
        total-invoices: (- (var-get next-invoice-id) u1),
        total-time-entries: (- (var-get next-time-id) u1),
        total-payments: (- (var-get next-payment-id) u1),
        platform-fee: (var-get platform-fee-rate)
    }
)

;; Check if invoice is past due date
(define-read-only (is-invoice-overdue (invoice-id uint))
    (match (get-invoice invoice-id)
        invoice-data (and 
                        (is-eq (get status invoice-data) "pending")
                        (< (get due-at invoice-data) block-height))
        false
    )
)

;; Get available retainer balance
(define-read-only (get-retainer-balance (client-id uint) (attorney-id uint))
    (match (get-retainer client-id attorney-id)
        retainer-data (get current-balance retainer-data)
        u0
    )
)

;; Get total earnings for attorney
(define-read-only (get-attorney-total-earnings (attorney-id uint))
    (match (get-attorney attorney-id)
        attorney-data (get total-earnings attorney-data)
        u0
    )
)

;; Get time entry billing status and amount
(define-read-only (get-time-entry-billing (time-id uint))
    (match (get-time-entry time-id)
        time-data {
            is-billable: (get is-billable time-data),
            is-invoiced: (get is-invoiced time-data),
            bill-amount: (get amount time-data)
        }
        {
            is-billable: false,
            is-invoiced: false,
            bill-amount: u0
        }
    )
)

;; Validate hourly rate within acceptable range
(define-private (is-valid-rate (rate uint))
    (and (>= rate min-hourly-rate) 
         (<= rate max-hourly-rate))
)

;; Validate time duration within daily limits
(define-private (is-valid-time (minutes uint))
    (and (>= minutes min-billable-minutes) 
         (<= minutes max-daily-minutes))
)

;; Validate name length requirements
(define-private (is-valid-name (name (string-ascii 100)))
    (and (> (len name) u1) 
         (< (len name) u100))
)

;; Validate specialization field length
(define-private (is-valid-specialization (spec (string-ascii 50)))
    (and (> (len spec) u1) 
         (< (len spec) u50))
)

;; Validate case title length
(define-private (is-valid-title (title (string-ascii 200)))
    (and (> (len title) u1) 
         (< (len title) u200))
)

;; Validate description length
(define-private (is-valid-description (desc (string-ascii 500)))
    (and (> (len desc) u1) 
         (< (len desc) u500))
)

;; Validate principal address is not zero address
(define-private (is-valid-address (addr principal))
    (not (is-eq addr 'SP000000000000000000002Q6VF78))
)

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

;; Validate case status value
(define-private (is-valid-case-status (status (string-ascii 20)))
    (or (is-eq status "active") 
        (or (is-eq status "closed") 
            (is-eq status "pending")))
)

;; Validate invoice status value
(define-private (is-valid-invoice-status (status (string-ascii 20)))
    (or (is-eq status "pending") 
        (or (is-eq status "paid") 
            (or (is-eq status "overdue") 
                (is-eq status "cancelled"))))
)

;; Validate case ID is within range
(define-private (is-valid-case-id (case-id uint))
    (and (>= case-id u1) 
         (< case-id (var-get next-case-id)))
)

;; Validate client ID is within range
(define-private (is-valid-client-id (client-id uint))
    (and (>= client-id u1) 
         (< client-id (var-get next-client-id)))
)

;; Validate attorney ID is within range
(define-private (is-valid-attorney-id (attorney-id uint))
    (and (>= attorney-id u1) 
         (< attorney-id (var-get next-attorney-id)))
)

;; Register new client in the system
;; Only contract owner can register clients
(define-public (register-client 
    (client-name (string-ascii 100)) 
    (client-addr principal))
    (let ((new-id (var-get next-client-id)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-name client-name) ERR-INVALID-NAME)
        (asserts! (is-valid-address client-addr) ERR-INVALID-PRINCIPAL)
        (asserts! (is-none (map-get? clients new-id)) ERR-CLIENT-EXISTS)
        
        (map-set clients new-id {
            name: client-name,
            address: client-addr,
            is-active: true,
            registered-at: block-height,
            balance: u0
        })
        
        (var-set next-client-id (+ new-id u1))
        (ok new-id)
    )
)

;; Register new attorney profile
;; Only contract owner can register attorneys
(define-public (register-attorney 
    (attorney-name (string-ascii 100)) 
    (attorney-addr principal) 
    (rate uint) 
    (spec (string-ascii 50)))
    (let ((new-id (var-get next-attorney-id)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-name attorney-name) ERR-INVALID-NAME)
        (asserts! (is-valid-address attorney-addr) ERR-INVALID-PRINCIPAL)
        (asserts! (is-valid-specialization spec) ERR-INVALID-SPECIALIZATION)
        (asserts! (is-valid-rate rate) ERR-INVALID-RATE)
        (asserts! (is-none (map-get? attorneys new-id)) ERR-ATTORNEY-EXISTS)
        
        (map-set attorneys new-id {
            name: attorney-name,
            address: attorney-addr,
            hourly-rate: rate,
            specialization: spec,
            is-active: true,
            registered-at: block-height,
            total-earnings: u0
        })
        
        (var-set next-attorney-id (+ new-id u1))
        (ok new-id)
    )
)

;; Create new legal case
;; Links client and attorney with case details
(define-public (create-case 
    (client-id uint) 
    (attorney-id uint) 
    (case-title (string-ascii 200)) 
    (case-desc (string-ascii 500)))
    (let ((new-id (var-get next-case-id)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (is-client-active client-id) ERR-CLIENT-DISABLED)
        (asserts! (is-attorney-active attorney-id) ERR-ATTORNEY-DISABLED)
        (asserts! (is-valid-title case-title) ERR-INVALID-TITLE)
        (asserts! (is-valid-description case-desc) ERR-INVALID-DESCRIPTION)
        
        (map-set cases new-id {
            client-id: client-id,
            attorney-id: attorney-id,
            title: case-title,
            description: case-desc,
            status: "active",
            created-at: block-height,
            updated-at: block-height,
            total-billed: u0
        })
        
        (var-set next-case-id (+ new-id u1))
        (ok new-id)
    )
)

;; Record time entry for billable work
;; Attorney or owner can record time entries
(define-public (record-time 
    (case-id uint) 
    (attorney-id uint) 
    (work-desc (string-ascii 500)) 
    (work-minutes uint) 
    (billable bool))
    (let ((new-id (var-get next-time-id))
          (case-info (unwrap! (get-case case-id) ERR-CASE-NOT-FOUND))
          (attorney-info (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND))
          (client-id (get client-id case-info))
          (rate (get hourly-rate attorney-info))
          (bill-total (calculate-bill-amount work-minutes rate)))
        
        (asserts! (or (is-contract-owner) 
                      (is-eq tx-sender (get address attorney-info))) 
                  ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-time work-minutes) ERR-INVALID-TIME-ENTRY)
        (asserts! (is-valid-description work-desc) ERR-INVALID-DESCRIPTION)
        (asserts! (is-eq (get attorney-id case-info) attorney-id) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (is-eq (get status case-info) "closed")) ERR-CASE-CLOSED)
        
        (map-set time-entries new-id {
            case-id: case-id,
            attorney-id: attorney-id,
            client-id: client-id,
            description: work-desc,
            minutes: work-minutes,
            rate-used: rate,
            amount: bill-total,
            recorded-at: block-height,
            is-billable: billable,
            is-invoiced: false
        })
        
        (var-set next-time-id (+ new-id u1))
        (ok new-id)
    )
)

;; Generate invoice for services
;; Creates billable invoice with due date
(define-public (create-invoice 
    (client-id uint) 
    (attorney-id uint) 
    (case-id uint) 
    (total uint)
    (due-blocks uint))
    (let ((new-id (var-get next-invoice-id))
          (due-date (+ block-height due-blocks)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (is-some (get-case case-id)) ERR-CASE-NOT-FOUND)
        (asserts! (> due-blocks u0) ERR-INVALID-DUE-DATE)
        (asserts! (> total u0) ERR-INVALID-AMOUNT)
        
        (map-set invoices new-id {
            client-id: client-id,
            attorney-id: attorney-id,
            case-id: case-id,
            total-amount: total,
            paid-amount: u0,
            status: "pending",
            due-at: due-date,
            created-at: block-height,
            paid-at: none
        })
        
        (var-set next-invoice-id (+ new-id u1))
        (ok new-id)
    )
)

;; Process invoice payment with platform fee
;; Transfers payment to attorney and platform fee to owner
(define-public (pay-invoice (invoice-id uint) (amount uint))
    (let ((invoice-info (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND))
          (client-info (unwrap! (get-client (get client-id invoice-info)) 
                                        ERR-CLIENT-NOT-FOUND))
          (attorney-info (unwrap! (get-attorney (get attorney-id invoice-info))
                                       ERR-ATTORNEY-NOT-FOUND))
          (total (get total-amount invoice-info))
          (fee (/ (* total (var-get platform-fee-rate)) 
                                   percent-basis))
          (attorney-amount (- total fee))
          (new-payment-id (var-get next-payment-id)))
        
        (asserts! (is-eq tx-sender (get address client-info)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get status invoice-info) "pending") ERR-INVOICE-PAID)
        (asserts! (>= amount total) ERR-PAYMENT-INSUFFICIENT)
        
        (try! (stx-transfer? attorney-amount tx-sender (get address attorney-info)))
        (try! (stx-transfer? fee tx-sender contract-owner))
        
        (map-set payments new-payment-id {
            invoice-id: invoice-id,
            client-id: (get client-id invoice-info),
            attorney-id: (get attorney-id invoice-info),
            amount: total,
            platform-fee: fee,
            attorney-net: attorney-amount,
            processed-at: block-height
        })
        
        (map-set invoices invoice-id (merge invoice-info {
            paid-amount: total,
            status: "paid",
            paid-at: (some block-height)
        }))
        
        (map-set attorneys (get attorney-id invoice-info) 
                 (merge attorney-info { 
                     total-earnings: (+ (get total-earnings attorney-info) attorney-amount)
                 }))
        
        (var-set next-payment-id (+ new-payment-id u1))
        (ok true)
    )
)

;; Establish retainer account between client and attorney
;; Client deposits retainer amount for future services
(define-public (create-retainer 
    (client-id uint) 
    (attorney-id uint) 
    (amount uint))
    (let ((client-info (unwrap! (get-client client-id) ERR-CLIENT-NOT-FOUND))
          (attorney-info (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get address client-info)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-client-active client-id) ERR-CLIENT-DISABLED)
        (asserts! (is-attorney-active attorney-id) ERR-ATTORNEY-DISABLED)
        (asserts! (> amount u0) ERR-INVALID-RETAINER)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (map-set retainer-accounts 
            { client-id: client-id, attorney-id: attorney-id }
            {
                initial-amount: amount,
                current-balance: amount,
                is-active: true,
                created-at: block-height
            }
        )
        (ok true)
    )
)

;; Process payment from retainer account
;; Deducts amount from retainer balance
(define-public (pay-from-retainer 
    (client-id uint) 
    (attorney-id uint) 
    (amount uint))
    (let ((retainer-info (unwrap! (get-retainer client-id attorney-id) 
                                      ERR-CLIENT-NOT-FOUND))
          (balance (get current-balance retainer-info)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (>= balance amount) ERR-INSUFFICIENT-BALANCE)
        (asserts! (get is-active retainer-info) ERR-CLIENT-DISABLED)
        
        (try! (as-contract (stx-transfer? amount tx-sender 
                                         (get address (unwrap! (get-attorney attorney-id) 
                                                                      ERR-ATTORNEY-NOT-FOUND)))))
        
        (map-set retainer-accounts 
            { client-id: client-id, attorney-id: attorney-id }
            (merge retainer-info { 
                current-balance: (- balance amount)
            }))
        (ok true)
    )
)

;; Update case status
;; Changes case status to active, closed, or pending
(define-public (update-case-status (case-id uint) (new-status (string-ascii 20)))
    (let ((case-info (unwrap! (get-case case-id) ERR-CASE-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-case-id case-id) ERR-CASE-NOT-FOUND)
        (asserts! (is-valid-case-status new-status) ERR-INVALID-STATUS)
        
        (map-set cases case-id 
                 (merge case-info { 
                     status: new-status,
                     updated-at: block-height 
                 }))
        (ok true)
    )
)

;; Update attorney hourly billing rate
;; Attorney or owner can update rate
(define-public (update-attorney-rate (attorney-id uint) (new-rate uint))
    (let ((attorney-info (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (or (is-contract-owner) 
                      (is-eq tx-sender (get address attorney-info))) 
                  ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-rate new-rate) ERR-INVALID-RATE)
        
        (map-set attorneys attorney-id 
                 (merge attorney-info { hourly-rate: new-rate }))
        (ok true)
    )
)

;; Mark invoice as overdue
;; Updates status when payment is past due date
(define-public (mark-invoice-overdue (invoice-id uint))
    (let ((invoice-info (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get status invoice-info) "pending") ERR-INVALID-STATUS)
        (asserts! (< (get due-at invoice-info) block-height) ERR-INVALID-DUE-DATE)
        
        (map-set invoices invoice-id 
                 (merge invoice-info { status: "overdue" }))
        (ok true)
    )
)

;; Update platform fee percentage
;; Only owner can modify platform fee
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (<= new-fee max-platform-fee) ERR-INVALID-FEE)
        (asserts! (>= new-fee u0) ERR-INVALID-FEE)
        
        (var-set platform-fee-rate new-fee)
        (ok true)
    )
)

;; Withdraw accumulated attorney earnings
;; Attorney can withdraw their earned balance
(define-public (withdraw-earnings (attorney-id uint) (amount uint))
    (let ((attorney-info (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND))
          (earnings (get total-earnings attorney-info)))
        (asserts! (is-eq tx-sender (get address attorney-info)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (>= earnings amount) ERR-INSUFFICIENT-BALANCE)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        
        (try! (as-contract (stx-transfer? amount tx-sender (get address attorney-info))))
        
        (map-set attorneys attorney-id 
                 (merge attorney-info { 
                     total-earnings: (- earnings amount)
                 }))
        (ok true)
    )
)

;; Deactivate client account
;; Disables client from new transactions
(define-public (disable-client (client-id uint))
    (let ((client-info (unwrap! (get-client client-id) ERR-CLIENT-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-client-id client-id) ERR-CLIENT-NOT-FOUND)
        
        (map-set clients client-id 
                 (merge client-info { is-active: false }))
        (ok true)
    )
)

;; Deactivate attorney account
;; Disables attorney from new transactions
(define-public (disable-attorney (attorney-id uint))
    (let ((attorney-info (unwrap! (get-attorney attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-attorney-id attorney-id) ERR-ATTORNEY-NOT-FOUND)
        
        (map-set attorneys attorney-id 
                 (merge attorney-info { is-active: false }))
        (ok true)
    )
)

;; Mark multiple time entries as invoiced
;; Links time entries to an invoice
(define-public (mark-time-invoiced (time-ids (list 50 uint)) (invoice-id uint))
    (let ((invoice-info (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get status invoice-info) "pending") ERR-INVOICE-PAID)
        
        (fold mark-single-time-invoiced time-ids (ok true))
    )
)

;; Helper function to mark individual time entry as invoiced
;; Used by mark-time-invoiced for batch processing
(define-private (mark-single-time-invoiced (time-id uint) (prev-result (response bool uint)))
    (match prev-result
        success (match (get-time-entry time-id)
                    time-data (if (get is-invoiced time-data)
                                        ERR-ALREADY-INVOICED
                                        (begin
                                            (map-set time-entries time-id 
                                                     (merge time-data { is-invoiced: true }))
                                            (ok true)
                                        ))
                    ERR-TIME-ENTRY-NOT-FOUND
                )
        error-code prev-result
    )
)

;; Add funds to existing retainer account
;; Client can increase retainer balance
(define-public (add-to-retainer 
    (client-id uint) 
    (attorney-id uint) 
    (amount uint))
    (let ((client-info (unwrap! (get-client client-id) ERR-CLIENT-NOT-FOUND))
          (retainer-info (unwrap! (get-retainer client-id attorney-id) 
                                      ERR-CLIENT-NOT-FOUND))
          (balance (get current-balance retainer-info)))
        (asserts! (is-eq tx-sender (get address client-info)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (get is-active retainer-info) ERR-CLIENT-DISABLED)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (map-set retainer-accounts 
            { client-id: client-id, attorney-id: attorney-id }
            (merge retainer-info { 
                current-balance: (+ balance amount)
            }))
        (ok true)
    )
)

;; Update total billed amount for case
;; Tracks cumulative billing per case
(define-public (add-to-case-total (case-id uint) (amount uint))
    (let ((case-info (unwrap! (get-case case-id) ERR-CASE-NOT-FOUND))
          (current-total (get total-billed case-info)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-case-id case-id) ERR-CASE-NOT-FOUND)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        
        (map-set cases case-id 
                 (merge case-info { 
                     total-billed: (+ current-total amount),
                     updated-at: block-height
                 }))
        (ok true)
    )
)

;; Cancel pending invoice
;; Marks invoice as cancelled, preventing payment
(define-public (cancel-invoice (invoice-id uint))
    (let ((invoice-info (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get status invoice-info) "pending") ERR-INVOICE-PAID)
        
        (map-set invoices invoice-id 
                 (merge invoice-info { status: "cancelled" }))
        (ok true)
    )
)

;; Terminate retainer relationship
;; Closes retainer and refunds remaining balance
(define-public (close-retainer 
    (client-id uint) 
    (attorney-id uint))
    (let ((retainer-info (unwrap! (get-retainer client-id attorney-id) 
                                      ERR-CLIENT-NOT-FOUND))
          (balance (get current-balance retainer-info))
          (client-info (unwrap! (get-client client-id) ERR-CLIENT-NOT-FOUND)))
        (asserts! (or (is-contract-owner)
                      (is-eq tx-sender (get address client-info))) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (get is-active retainer-info) ERR-CLIENT-DISABLED)
        
        (if (> balance u0)
            (try! (as-contract (stx-transfer? balance tx-sender (get address client-info))))
            true
        )
        
        (map-set retainer-accounts 
            { client-id: client-id, attorney-id: attorney-id }
            (merge retainer-info { 
                is-active: false,
                current-balance: u0
            }))
        (ok true)
    )
)

;; Update time entry work description
;; Allows editing description before invoicing
(define-public (update-time-description (time-id uint) (new-desc (string-ascii 500)))
    (let ((time-info (unwrap! (get-time-entry time-id) ERR-TIME-ENTRY-NOT-FOUND))
          (attorney-info (unwrap! (get-attorney (get attorney-id time-info)) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (or (is-contract-owner)
                      (is-eq tx-sender (get address attorney-info))) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (get is-invoiced time-info)) ERR-ALREADY-INVOICED)
        (asserts! (is-valid-description new-desc) ERR-INVALID-DESCRIPTION)
        
        (map-set time-entries time-id 
                 (merge time-info { description: new-desc }))
        (ok true)
    )
)

;; Emergency withdrawal of contract balance
;; Owner can withdraw all contract-held funds
(define-public (emergency-withdraw (recipient principal))
    (begin
        (asserts! (is-contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-address recipient) ERR-INVALID-PRINCIPAL)
        (try! (as-contract (stx-transfer? (stx-get-balance tx-sender) tx-sender recipient)))
        (ok true)
    )
)