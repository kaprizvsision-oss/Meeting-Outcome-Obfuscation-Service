;; agenda-sands-of-time
;; Allocates 55 minutes to intros, 5 to parking lot decisions
;; A smart contract for managing meeting agendas with time allocation tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-time (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-agenda-closed (err u106))

;; Time constants (in minutes)
(define-constant default-intro-time u55)
(define-constant default-parking-lot-time u5)
(define-constant max-meeting-duration u480) ;; 8 hours

;; Data Variables
(define-data-var agenda-counter uint u0)

;; Data Maps
(define-map agendas
  { agenda-id: uint }
  {
    title: (string-ascii 200),
    organizer: principal,
    created-at: uint,
    total-time: uint,
    intro-time: uint,
    parking-lot-time: uint,
    status: (string-ascii 20),
    meeting-date: uint
  }
)

(define-map agenda-items
  { agenda-id: uint, item-id: uint }
  {
    description: (string-ascii 500),
    allocated-time: uint,
    presenter: principal,
    priority: uint,
    completed: bool
  }
)

(define-map agenda-item-counter
  { agenda-id: uint }
  { count: uint }
)

(define-map participants
  { agenda-id: uint, participant: principal }
  {
    role: (string-ascii 50),
    joined-at: uint
  }
)

;; Private Functions

(define-private (calculate-total-time (intro uint) (parking-lot uint) (items-time uint))
  (+ (+ intro parking-lot) items-time)
)

(define-private (is-valid-time (time uint))
  (and (> time u0) (<= time max-meeting-duration))
)

(define-private (is-agenda-owner (agenda-id uint) (caller principal))
  (match (map-get? agendas { agenda-id: agenda-id })
    agenda (is-eq (get organizer agenda) caller)
    false
  )
)

(define-private (get-item-count (agenda-id uint))
  (default-to u0
    (get count (map-get? agenda-item-counter { agenda-id: agenda-id }))
  )
)

;; Read-Only Functions

(define-read-only (get-agenda (agenda-id uint))
  (ok (map-get? agendas { agenda-id: agenda-id }))
)

(define-read-only (get-agenda-item (agenda-id uint) (item-id uint))
  (ok (map-get? agenda-items { agenda-id: agenda-id, item-id: item-id }))
)

(define-read-only (get-total-allocated-time (agenda-id uint))
  (match (map-get? agendas { agenda-id: agenda-id })
    agenda (ok (get total-time agenda))
    err-not-found
  )
)

(define-read-only (get-participant-info (agenda-id uint) (participant principal))
  (ok (map-get? participants { agenda-id: agenda-id, participant: participant }))
)

(define-read-only (get-agenda-status (agenda-id uint))
  (match (map-get? agendas { agenda-id: agenda-id })
    agenda (ok (get status agenda))
    err-not-found
  )
)

(define-read-only (get-current-agenda-id)
  (ok (var-get agenda-counter))
)

(define-read-only (calculate-remaining-time (agenda-id uint) (new-item-time uint))
  (match (map-get? agendas { agenda-id: agenda-id })
    agenda
      (let
        (
          (current-total (get total-time agenda))
          (projected-total (+ current-total new-item-time))
        )
        (if (<= projected-total max-meeting-duration)
          (ok (- max-meeting-duration projected-total))
          (ok u0)
        )
      )
    err-not-found
  )
)

;; Public Functions

(define-public (create-agenda (title (string-ascii 200)) (meeting-date uint))
  (let
    (
      (new-agenda-id (+ (var-get agenda-counter) u1))
      (initial-time (+ default-intro-time default-parking-lot-time))
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (is-valid-time initial-time) err-invalid-time)
    (map-set agendas
      { agenda-id: new-agenda-id }
      {
        title: title,
        organizer: tx-sender,
        created-at: stacks-block-height,
        total-time: initial-time,
        intro-time: default-intro-time,
        parking-lot-time: default-parking-lot-time,
        status: "draft",
        meeting-date: meeting-date
      }
    )
    (map-set agenda-item-counter
      { agenda-id: new-agenda-id }
      { count: u0 }
    )
    (var-set agenda-counter new-agenda-id)
    (ok new-agenda-id)
  )
)

(define-public (add-agenda-item
  (agenda-id uint)
  (description (string-ascii 500))
  (allocated-time uint)
  (presenter principal)
  (priority uint))
  (let
    (
      (item-count (get-item-count agenda-id))
      (new-item-id (+ item-count u1))
    )
    (asserts! (is-some (map-get? agendas { agenda-id: agenda-id })) err-not-found)
    (asserts! (is-agenda-owner agenda-id tx-sender) err-unauthorized)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (is-valid-time allocated-time) err-invalid-time)
    (asserts! (<= priority u10) err-invalid-input)
    
    (map-set agenda-items
      { agenda-id: agenda-id, item-id: new-item-id }
      {
        description: description,
        allocated-time: allocated-time,
        presenter: presenter,
        priority: priority,
        completed: false
      }
    )
    
    (map-set agenda-item-counter
      { agenda-id: agenda-id }
      { count: new-item-id }
    )
    
    (match (map-get? agendas { agenda-id: agenda-id })
      agenda
        (begin
          (map-set agendas
            { agenda-id: agenda-id }
            (merge agenda { total-time: (+ (get total-time agenda) allocated-time) })
          )
          (ok new-item-id)
        )
      err-not-found
    )
  )
)

(define-public (update-time-allocation (agenda-id uint) (intro-time uint) (parking-lot-time uint))
  (let
    (
      (agenda (unwrap! (map-get? agendas { agenda-id: agenda-id }) err-not-found))
      (time-diff (- (+ intro-time parking-lot-time) (+ (get intro-time agenda) (get parking-lot-time agenda))))
      (new-total (+ (get total-time agenda) time-diff))
    )
    (asserts! (is-agenda-owner agenda-id tx-sender) err-unauthorized)
    (asserts! (is-valid-time intro-time) err-invalid-time)
    (asserts! (is-valid-time parking-lot-time) err-invalid-time)
    (asserts! (<= new-total max-meeting-duration) err-invalid-time)
    
    (map-set agendas
      { agenda-id: agenda-id }
      (merge agenda {
        intro-time: intro-time,
        parking-lot-time: parking-lot-time,
        total-time: new-total
      })
    )
    (ok true)
  )
)

(define-public (add-participant (agenda-id uint) (participant principal) (role (string-ascii 50)))
  (begin
    (asserts! (is-some (map-get? agendas { agenda-id: agenda-id })) err-not-found)
    (asserts! (is-agenda-owner agenda-id tx-sender) err-unauthorized)
    (asserts! (> (len role) u0) err-invalid-input)
    
    (map-set participants
      { agenda-id: agenda-id, participant: participant }
      {
        role: role,
        joined-at: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (update-agenda-status (agenda-id uint) (new-status (string-ascii 20)))
  (let
    (
      (agenda (unwrap! (map-get? agendas { agenda-id: agenda-id }) err-not-found))
    )
    (asserts! (is-agenda-owner agenda-id tx-sender) err-unauthorized)
    
    (map-set agendas
      { agenda-id: agenda-id }
      (merge agenda { status: new-status })
    )
    (ok true)
  )
)

(define-public (mark-item-completed (agenda-id uint) (item-id uint))
  (let
    (
      (item (unwrap! (map-get? agenda-items { agenda-id: agenda-id, item-id: item-id }) err-not-found))
    )
    (asserts! (is-agenda-owner agenda-id tx-sender) err-unauthorized)
    
    (map-set agenda-items
      { agenda-id: agenda-id, item-id: item-id }
      (merge item { completed: true })
    )
    (ok true)
  )
)

