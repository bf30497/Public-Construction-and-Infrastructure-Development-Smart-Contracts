;; Public Works Project Bidding Contract
;; Manages competitive bidding for roads, bridges, and infrastructure projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-BID (err u102))
(define-constant ERR-BIDDING-CLOSED (err u103))
(define-constant ERR-BID-TOO-LOW (err u104))
(define-constant ERR-ALREADY-AWARDED (err u105))

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var bid-counter uint u0)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    project-type: (string-ascii 20),
    estimated-cost: uint,
    deadline: uint,
    status: (string-ascii 20),
    winner: (optional principal),
    created-by: principal,
    created-at: uint
  }
)

(define-map bids
  { bid-id: uint }
  {
    project-id: uint,
    bidder: principal,
    amount: uint,
    proposal: (string-ascii 500),
    submitted-at: uint,
    status: (string-ascii 20)
  }
)

(define-map project-managers
  { manager: principal }
  { authorized: bool }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-project-manager)
  (default-to false (get authorized (map-get? project-managers { manager: tx-sender })))
)

(define-private (is-authorized)
  (or (is-contract-owner) (is-project-manager))
)

;; Administrative Functions
(define-public (add-project-manager (manager principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (map-set project-managers { manager: manager } { authorized: true }))
  )
)

(define-public (remove-project-manager (manager principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (map-delete project-managers { manager: manager }))
  )
)

;; Project Management Functions
(define-public (create-project
  (title (string-ascii 100))
  (description (string-ascii 500))
  (project-type (string-ascii 20))
  (estimated-cost uint)
  (deadline uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
    )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (> estimated-cost u0) ERR-INVALID-BID)
    (asserts! (> deadline block-height) ERR-INVALID-BID)

    (map-set projects
      { project-id: project-id }
      {
        title: title,
        description: description,
        project-type: project-type,
        estimated-cost: estimated-cost,
        deadline: deadline,
        status: "open",
        winner: none,
        created-by: tx-sender,
        created-at: block-height
      }
    )
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (submit-bid
  (project-id uint)
  (amount uint)
  (proposal (string-ascii 500)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (bid-id (+ (var-get bid-counter) u1))
    )
    (asserts! (is-eq (get status project) "open") ERR-BIDDING-CLOSED)
    (asserts! (< block-height (get deadline project)) ERR-BIDDING-CLOSED)
    (asserts! (> amount u0) ERR-INVALID-BID)
    (asserts! (<= amount (* (get estimated-cost project) u2)) ERR-BID-TOO-LOW)

    (map-set bids
      { bid-id: bid-id }
      {
        project-id: project-id,
        bidder: tx-sender,
        amount: amount,
        proposal: proposal,
        submitted-at: block-height,
        status: "submitted"
      }
    )
    (var-set bid-counter bid-id)
    (ok bid-id)
  )
)

(define-public (award-contract (project-id uint) (winning-bid-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (bid (unwrap! (map-get? bids { bid-id: winning-bid-id }) ERR-INVALID-BID))
    )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status project) "open") ERR-ALREADY-AWARDED)
    (asserts! (is-eq (get project-id bid) project-id) ERR-INVALID-BID)

    (map-set projects
      { project-id: project-id }
      (merge project {
        status: "awarded",
        winner: (some (get bidder bid))
      })
    )

    (map-set bids
      { bid-id: winning-bid-id }
      (merge bid { status: "accepted" })
    )

    (ok true)
  )
)

(define-public (close-bidding (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status project) "open") ERR-BIDDING-CLOSED)

    (map-set projects
      { project-id: project-id }
      (merge project { status: "closed" })
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-bid (bid-id uint))
  (map-get? bids { bid-id: bid-id })
)

(define-read-only (get-project-count)
  (var-get project-counter)
)

(define-read-only (get-bid-count)
  (var-get bid-counter)
)

(define-read-only (is-manager (manager principal))
  (default-to false (get authorized (map-get? project-managers { manager: manager })))
)
