;; Event Ticketing Verification System
;; Anti-fraud ticketing with controlled resale and entry validation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-event-not-found (err u101))
(define-constant err-ticket-not-found (err u102))
(define-constant err-not-ticket-owner (err u103))
(define-constant err-ticket-already-used (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-event-sold-out (err u106))
(define-constant err-resale-price-exceeded (err u107))
(define-constant err-ticket-not-for-resale (err u108))
(define-constant err-invalid-transfer (err u109))
(define-constant err-event-ended (err u110))
(define-constant err-ticket-revoked (err u111))

;; Resale fee percentage (5%)
(define-constant resale-fee-percentage u5)

;; Data Variables
(define-data-var event-counter uint u0)
(define-data-var ticket-counter uint u0)

;; Event Data Structure
(define-map events
    uint
    {
        name: (string-ascii 100),
        organizer: principal,
        capacity: uint,
        price: uint,
        max-resale-price: uint,
        tickets-sold: uint,
        event-date: uint,
        is-active: bool,
        revenue: uint
    }
)

;; Ticket Data Structure
(define-map tickets
    uint
    {
        event-id: uint,
        owner: principal,
        purchase-price: uint,
        is-used: bool,
        is-revoked: bool,
        check-in-time: (optional uint),
        original-buyer: principal,
        transfer-count: uint
    }
)

;; Resale Listings
(define-map resale-listings
    uint
    {
        ticket-id: uint,
        seller: principal,
        asking-price: uint,
        listed-at: uint,
        is-active: bool
    }
)

(define-data-var resale-counter uint u0)

;; Transfer History
(define-map transfer-history
    {ticket-id: uint, transfer-index: uint}
    {
        from: principal,
        to: principal,
        price: uint,
        timestamp: uint
    }
)

;; Event ticket ownership lookup
(define-map ticket-to-event
    uint
    uint
)

;; Read-only functions

;; Get event details
(define-read-only (get-event-info (event-id uint))
    (ok (map-get? events event-id))
)

;; Get ticket details
(define-read-only (get-ticket-info (ticket-id uint))
    (ok (map-get? tickets ticket-id))
)

;; Get resale listing details
(define-read-only (get-resale-listing (listing-id uint))
    (ok (map-get? resale-listings listing-id))
)

;; Check if ticket is valid for entry
(define-read-only (is-ticket-valid (ticket-id uint))
    (match (map-get? tickets ticket-id)
        ticket-data
            (ok (and 
                (not (get is-used ticket-data))
                (not (get is-revoked ticket-data))
            ))
        (ok false)
    )
)

;; Get ticket owner
(define-read-only (get-ticket-owner (ticket-id uint))
    (ok (get owner (unwrap! (map-get? tickets ticket-id) err-ticket-not-found)))
)

;; Get event statistics
(define-read-only (get-event-stats (event-id uint))
    (match (map-get? events event-id)
        event-data
            (ok {
                tickets-sold: (get tickets-sold event-data),
                capacity: (get capacity event-data),
                revenue: (get revenue event-data),
                available: (- (get capacity event-data) (get tickets-sold event-data))
            })
        err-event-not-found
    )
)

;; Get transfer history
(define-read-only (get-transfer-info (ticket-id uint) (transfer-index uint))
    (ok (map-get? transfer-history {ticket-id: ticket-id, transfer-index: transfer-index}))
)

;; Public functions

;; Create a new event
(define-public (create-event 
    (name (string-ascii 100))
    (capacity uint)
    (price uint)
    (max-resale-multiplier uint)
    (event-date uint)
)
    (let
        (
            (event-id (+ (var-get event-counter) u1))
            (max-resale (+ price (* price max-resale-multiplier)))
        )
        (asserts! (> capacity u0) err-event-not-found)
        (asserts! (> price u0) err-invalid-price)
        
        (map-set events event-id {
            name: name,
            organizer: tx-sender,
            capacity: capacity,
            price: price,
            max-resale-price: max-resale,
            tickets-sold: u0,
            event-date: event-date,
            is-active: true,
            revenue: u0
        })
        
        (var-set event-counter event-id)
        (ok event-id)
    )
)

;; Mint a ticket for an event
(define-public (mint-ticket (event-id uint) (buyer principal))
    (let
        (
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
            (ticket-id (+ (var-get ticket-counter) u1))
            (ticket-price (get price event-data))
        )
        ;; Check event is active
        (asserts! (get is-active event-data) err-event-ended)
        
        ;; Check capacity
        (asserts! (< (get tickets-sold event-data) (get capacity event-data)) err-event-sold-out)
        
        ;; Transfer payment to contract
        (try! (stx-transfer? ticket-price tx-sender (as-contract tx-sender)))
        
        ;; Create ticket
        (map-set tickets ticket-id {
            event-id: event-id,
            owner: buyer,
            purchase-price: ticket-price,
            is-used: false,
            is-revoked: false,
            check-in-time: none,
            original-buyer: buyer,
            transfer-count: u0
        })
        
        ;; Update event data
        (map-set events event-id
            (merge event-data {
                tickets-sold: (+ (get tickets-sold event-data) u1),
                revenue: (+ (get revenue event-data) ticket-price)
            })
        )
        
        (map-set ticket-to-event ticket-id event-id)
        (var-set ticket-counter ticket-id)
        
        (ok ticket-id)
    )
)

;; Transfer ticket to another user
(define-public (transfer-ticket (ticket-id uint) (recipient principal))
    (let
        (
            (ticket-data (unwrap! (map-get? tickets ticket-id) err-ticket-not-found))
            (sender tx-sender)
        )
        ;; Verify ownership
        (asserts! (is-eq (get owner ticket-data) sender) err-not-ticket-owner)
        
        ;; Check ticket is not used or revoked
        (asserts! (not (get is-used ticket-data)) err-ticket-already-used)
        (asserts! (not (get is-revoked ticket-data)) err-ticket-revoked)
        
        ;; Record transfer
        (map-set transfer-history 
            {ticket-id: ticket-id, transfer-index: (get transfer-count ticket-data)}
            {
                from: sender,
                to: recipient,
                price: u0,
                timestamp: block-height
            }
        )
        
        ;; Update ticket ownership
        (map-set tickets ticket-id
            (merge ticket-data {
                owner: recipient,
                transfer-count: (+ (get transfer-count ticket-data) u1)
            })
        )
        
        (ok true)
    )
)

;; List ticket for resale
(define-public (list-for-resale (ticket-id uint) (asking-price uint))
    (let
        (
            (ticket-data (unwrap! (map-get? tickets ticket-id) err-ticket-not-found))
            (event-id (get event-id ticket-data))
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
            (listing-id (+ (var-get resale-counter) u1))
        )
        ;; Verify ownership
        (asserts! (is-eq (get owner ticket-data) tx-sender) err-not-ticket-owner)
        
        ;; Check price cap
        (asserts! (<= asking-price (get max-resale-price event-data)) err-resale-price-exceeded)
        
        ;; Check ticket validity
        (asserts! (not (get is-used ticket-data)) err-ticket-already-used)
        (asserts! (not (get is-revoked ticket-data)) err-ticket-revoked)
        
        ;; Create listing
        (map-set resale-listings listing-id {
            ticket-id: ticket-id,
            seller: tx-sender,
            asking-price: asking-price,
            listed-at: block-height,
            is-active: true
        })
        
        (var-set resale-counter listing-id)
        (ok listing-id)
    )
)

;; Purchase ticket from resale market
(define-public (purchase-resale (listing-id uint))
    (let
        (
            (listing-data (unwrap! (map-get? resale-listings listing-id) err-ticket-not-found))
            (ticket-id (get ticket-id listing-data))
            (ticket-data (unwrap! (map-get? tickets ticket-id) err-ticket-not-found))
            (event-id (get event-id ticket-data))
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
            (asking-price (get asking-price listing-data))
            (seller (get seller listing-data))
            (organizer-fee (/ (* asking-price resale-fee-percentage) u100))
            (seller-proceeds (- asking-price organizer-fee))
        )
        ;; Check listing is active
        (asserts! (get is-active listing-data) err-ticket-not-for-resale)
        
        ;; Check ticket still valid
        (asserts! (not (get is-used ticket-data)) err-ticket-already-used)
        (asserts! (not (get is-revoked ticket-data)) err-ticket-revoked)
        
        ;; Transfer payment to seller
        (try! (stx-transfer? seller-proceeds tx-sender seller))
        
        ;; Transfer fee to organizer
        (try! (stx-transfer? organizer-fee tx-sender (get organizer event-data)))
        
        ;; Record transfer
        (map-set transfer-history
            {ticket-id: ticket-id, transfer-index: (get transfer-count ticket-data)}
            {
                from: seller,
                to: tx-sender,
                price: asking-price,
                timestamp: block-height
            }
        )
        
        ;; Update ticket ownership
        (map-set tickets ticket-id
            (merge ticket-data {
                owner: tx-sender,
                transfer-count: (+ (get transfer-count ticket-data) u1)
            })
        )
        
        ;; Deactivate listing
        (map-set resale-listings listing-id
            (merge listing-data {is-active: false})
        )
        
        (ok true)
    )
)

;; Cancel resale listing
(define-public (cancel-resale (listing-id uint))
    (let
        (
            (listing-data (unwrap! (map-get? resale-listings listing-id) err-ticket-not-found))
        )
        ;; Verify seller
        (asserts! (is-eq (get seller listing-data) tx-sender) err-not-authorized)
        
        ;; Deactivate listing
        (map-set resale-listings listing-id
            (merge listing-data {is-active: false})
        )
        
        (ok true)
    )
)

;; Validate and check-in ticket at event
(define-public (check-in-ticket (ticket-id uint))
    (let
        (
            (ticket-data (unwrap! (map-get? tickets ticket-id) err-ticket-not-found))
            (event-id (get event-id ticket-data))
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
        )
        ;; Only event organizer can check in tickets
        (asserts! (is-eq (get organizer event-data) tx-sender) err-not-authorized)
        
        ;; Check ticket is valid
        (asserts! (not (get is-used ticket-data)) err-ticket-already-used)
        (asserts! (not (get is-revoked ticket-data)) err-ticket-revoked)
        
        ;; Mark ticket as used
        (map-set tickets ticket-id
            (merge ticket-data {
                is-used: true,
                check-in-time: (some block-height)
            })
        )
        
        (ok true)
    )
)

;; Revoke ticket (for fraud or violations)
(define-public (revoke-ticket (ticket-id uint))
    (let
        (
            (ticket-data (unwrap! (map-get? tickets ticket-id) err-ticket-not-found))
            (event-id (get event-id ticket-data))
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
        )
        ;; Only event organizer can revoke
        (asserts! (is-eq (get organizer event-data) tx-sender) err-not-authorized)
        
        ;; Mark ticket as revoked
        (map-set tickets ticket-id
            (merge ticket-data {is-revoked: true})
        )
        
        (ok true)
    )
)

;; Withdraw event revenue
(define-public (withdraw-revenue (event-id uint))
    (let
        (
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
            (revenue (get revenue event-data))
        )
        ;; Only organizer can withdraw
        (asserts! (is-eq (get organizer event-data) tx-sender) err-not-authorized)
        (asserts! (> revenue u0) err-invalid-price)
        
        ;; Transfer revenue
        (try! (as-contract (stx-transfer? revenue tx-sender (get organizer event-data))))
        
        ;; Reset revenue counter
        (map-set events event-id
            (merge event-data {revenue: u0})
        )
        
        (ok revenue)
    )
)

;; Cancel event
(define-public (cancel-event (event-id uint))
    (let
        (
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
        )
        ;; Only organizer can cancel
        (asserts! (is-eq (get organizer event-data) tx-sender) err-not-authorized)
        
        ;; Mark event as inactive
        (map-set events event-id
            (merge event-data {is-active: false})
        )
        
        (ok true)
    )
)

;; Refund ticket
(define-public (refund-ticket (ticket-id uint))
    (let
        (
            (ticket-data (unwrap! (map-get? tickets ticket-id) err-ticket-not-found))
            (event-id (get event-id ticket-data))
            (event-data (unwrap! (map-get? events event-id) err-event-not-found))
            (refund-amount (get purchase-price ticket-data))
        )
        ;; Only organizer can process refunds
        (asserts! (is-eq (get organizer event-data) tx-sender) err-not-authorized)
        
        ;; Check ticket not used
        (asserts! (not (get is-used ticket-data)) err-ticket-already-used)
        
        ;; Transfer refund
        (try! (as-contract (stx-transfer? refund-amount tx-sender (get owner ticket-data))))
        
        ;; Mark ticket as revoked
        (map-set tickets ticket-id
            (merge ticket-data {is-revoked: true})
        )
        
        (ok true)
    )
)

