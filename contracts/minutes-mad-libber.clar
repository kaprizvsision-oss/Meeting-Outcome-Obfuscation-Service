;; minutes-mad-libber
;; Auto-fills notes with nouns and verbs you might have used
;; A smart contract for recording and managing meeting minutes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-already-exists (err u204))
(define-constant err-minutes-locked (err u205))
(define-constant err-invalid-status (err u206))

;; Status constants
(define-constant status-draft "draft")
(define-constant status-published "published")
(define-constant status-archived "archived")

;; Data Variables
(define-data-var minutes-counter uint u0)
(define-data-var action-item-counter uint u0)

;; Data Maps
(define-map meeting-minutes
  { minutes-id: uint }
  {
    meeting-title: (string-ascii 200),
    recorder: principal,
    created-at: uint,
    updated-at: uint,
    meeting-date: uint,
    duration: uint,
    attendees-count: uint,
    status: (string-ascii 20),
    agenda-reference: (optional uint)
  }
)

(define-map minutes-notes
  { minutes-id: uint, section-id: uint }
  {
    section-title: (string-ascii 100),
    content: (string-ascii 1000),
    timestamp: uint,
    author: principal
  }
)

(define-map action-items
  { action-id: uint }
  {
    minutes-id: uint,
    description: (string-ascii 500),
    assignee: principal,
    due-date: uint,
    priority: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map decisions
  { minutes-id: uint, decision-id: uint }
  {
    description: (string-ascii 500),
    decision-maker: principal,
    timestamp: uint,
    rationale: (string-ascii 500)
  }
)

(define-map attendees
  { minutes-id: uint, attendee: principal }
  {
    role: (string-ascii 50),
    present: bool,
    joined-at: uint
  }
)

(define-map section-counter
  { minutes-id: uint }
  { count: uint }
)

(define-map decision-counter
  { minutes-id: uint }
  { count: uint }
)

(define-map minutes-action-items
  { minutes-id: uint }
  { action-ids: (list 50 uint) }
)

;; Private Functions

(define-private (is-minutes-recorder (minutes-id uint) (caller principal))
  (match (map-get? meeting-minutes { minutes-id: minutes-id })
    minutes (is-eq (get recorder minutes) caller)
    false
  )
)

(define-private (is-valid-priority (priority uint))
  (and (>= priority u1) (<= priority u5))
)

(define-private (get-section-count (minutes-id uint))
  (default-to u0
    (get count (map-get? section-counter { minutes-id: minutes-id }))
  )
)

(define-private (get-decision-count (minutes-id uint))
  (default-to u0
    (get count (map-get? decision-counter { minutes-id: minutes-id }))
  )
)

(define-private (is-minutes-editable (minutes-id uint))
  (match (map-get? meeting-minutes { minutes-id: minutes-id })
    minutes (is-eq (get status minutes) status-draft)
    false
  )
)

;; Read-Only Functions

(define-read-only (get-minutes (minutes-id uint))
  (ok (map-get? meeting-minutes { minutes-id: minutes-id }))
)

(define-read-only (get-notes-section (minutes-id uint) (section-id uint))
  (ok (map-get? minutes-notes { minutes-id: minutes-id, section-id: section-id }))
)

(define-read-only (get-action-item (action-id uint))
  (ok (map-get? action-items { action-id: action-id }))
)

(define-read-only (get-decision (minutes-id uint) (decision-id uint))
  (ok (map-get? decisions { minutes-id: minutes-id, decision-id: decision-id }))
)

(define-read-only (get-attendee-info (minutes-id uint) (attendee principal))
  (ok (map-get? attendees { minutes-id: minutes-id, attendee: attendee }))
)

(define-read-only (get-minutes-status (minutes-id uint))
  (match (map-get? meeting-minutes { minutes-id: minutes-id })
    minutes (ok (get status minutes))
    err-not-found
  )
)

(define-read-only (get-current-minutes-id)
  (ok (var-get minutes-counter))
)

(define-read-only (get-minutes-action-items (minutes-id uint))
  (ok (map-get? minutes-action-items { minutes-id: minutes-id }))
)

(define-read-only (count-attendees (minutes-id uint))
  (match (map-get? meeting-minutes { minutes-id: minutes-id })
    minutes (ok (get attendees-count minutes))
    err-not-found
  )
)

;; Public Functions

(define-public (create-minutes 
  (meeting-title (string-ascii 200))
  (meeting-date uint)
  (duration uint)
  (agenda-ref (optional uint)))
  (let
    (
      (new-minutes-id (+ (var-get minutes-counter) u1))
    )
    (asserts! (> (len meeting-title) u0) err-invalid-input)
    (asserts! (> duration u0) err-invalid-input)
    
    (map-set meeting-minutes
      { minutes-id: new-minutes-id }
      {
        meeting-title: meeting-title,
        recorder: tx-sender,
        created-at: stacks-block-height,
        updated-at: stacks-block-height,
        meeting-date: meeting-date,
        duration: duration,
        attendees-count: u0,
        status: status-draft,
        agenda-reference: agenda-ref
      }
    )
    
    (map-set section-counter
      { minutes-id: new-minutes-id }
      { count: u0 }
    )
    
    (map-set decision-counter
      { minutes-id: new-minutes-id }
      { count: u0 }
    )
    
    (map-set minutes-action-items
      { minutes-id: new-minutes-id }
      { action-ids: (list) }
    )
    
    (var-set minutes-counter new-minutes-id)
    (ok new-minutes-id)
  )
)

(define-public (add-notes-section
  (minutes-id uint)
  (section-title (string-ascii 100))
  (content (string-ascii 1000)))
  (let
    (
      (section-count (get-section-count minutes-id))
      (new-section-id (+ section-count u1))
    )
    (asserts! (is-some (map-get? meeting-minutes { minutes-id: minutes-id })) err-not-found)
    (asserts! (is-minutes-recorder minutes-id tx-sender) err-unauthorized)
    (asserts! (is-minutes-editable minutes-id) err-minutes-locked)
    (asserts! (> (len section-title) u0) err-invalid-input)
    (asserts! (> (len content) u0) err-invalid-input)
    
    (map-set minutes-notes
      { minutes-id: minutes-id, section-id: new-section-id }
      {
        section-title: section-title,
        content: content,
        timestamp: stacks-block-height,
        author: tx-sender
      }
    )
    
    (map-set section-counter
      { minutes-id: minutes-id }
      { count: new-section-id }
    )
    
    (ok new-section-id)
  )
)

(define-public (create-action-item
  (minutes-id uint)
  (description (string-ascii 500))
  (assignee principal)
  (due-date uint)
  (priority uint))
  (let
    (
      (new-action-id (+ (var-get action-item-counter) u1))
      (current-action-ids (default-to (list) (get action-ids (map-get? minutes-action-items { minutes-id: minutes-id }))))
    )
    (asserts! (is-some (map-get? meeting-minutes { minutes-id: minutes-id })) err-not-found)
    (asserts! (is-minutes-recorder minutes-id tx-sender) err-unauthorized)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (is-valid-priority priority) err-invalid-input)
    
    (map-set action-items
      { action-id: new-action-id }
      {
        minutes-id: minutes-id,
        description: description,
        assignee: assignee,
        due-date: due-date,
        priority: priority,
        status: "pending",
        created-at: stacks-block-height,
        completed-at: none
      }
    )
    
    (map-set minutes-action-items
      { minutes-id: minutes-id }
      { action-ids: (unwrap-panic (as-max-len? (append current-action-ids new-action-id) u50)) }
    )
    
    (var-set action-item-counter new-action-id)
    (ok new-action-id)
  )
)

(define-public (add-decision
  (minutes-id uint)
  (description (string-ascii 500))
  (rationale (string-ascii 500)))
  (let
    (
      (decision-count (get-decision-count minutes-id))
      (new-decision-id (+ decision-count u1))
    )
    (asserts! (is-some (map-get? meeting-minutes { minutes-id: minutes-id })) err-not-found)
    (asserts! (is-minutes-recorder minutes-id tx-sender) err-unauthorized)
    (asserts! (is-minutes-editable minutes-id) err-minutes-locked)
    (asserts! (> (len description) u0) err-invalid-input)
    
    (map-set decisions
      { minutes-id: minutes-id, decision-id: new-decision-id }
      {
        description: description,
        decision-maker: tx-sender,
        timestamp: stacks-block-height,
        rationale: rationale
      }
    )
    
    (map-set decision-counter
      { minutes-id: minutes-id }
      { count: new-decision-id }
    )
    
    (ok new-decision-id)
  )
)

(define-public (add-attendee
  (minutes-id uint)
  (attendee principal)
  (role (string-ascii 50))
  (present bool))
  (let
    (
      (minutes (unwrap! (map-get? meeting-minutes { minutes-id: minutes-id }) err-not-found))
    )
    (asserts! (is-minutes-recorder minutes-id tx-sender) err-unauthorized)
    (asserts! (> (len role) u0) err-invalid-input)
    
    (map-set attendees
      { minutes-id: minutes-id, attendee: attendee }
      {
        role: role,
        present: present,
        joined-at: stacks-block-height
      }
    )
    
    (map-set meeting-minutes
      { minutes-id: minutes-id }
      (merge minutes { attendees-count: (+ (get attendees-count minutes) u1) })
    )
    
    (ok true)
  )
)

(define-public (update-action-item-status (action-id uint) (new-status (string-ascii 20)))
  (let
    (
      (action (unwrap! (map-get? action-items { action-id: action-id }) err-not-found))
      (minutes-id (get minutes-id action))
    )
    (asserts! (or 
      (is-minutes-recorder minutes-id tx-sender)
      (is-eq tx-sender (get assignee action))
    ) err-unauthorized)
    
    (map-set action-items
      { action-id: action-id }
      (merge action {
        status: new-status,
        completed-at: (if (is-eq new-status "completed")
          (some stacks-block-height)
          (get completed-at action)
        )
      })
    )
    (ok true)
  )
)

(define-public (publish-minutes (minutes-id uint))
  (let
    (
      (minutes (unwrap! (map-get? meeting-minutes { minutes-id: minutes-id }) err-not-found))
    )
    (asserts! (is-minutes-recorder minutes-id tx-sender) err-unauthorized)
    (asserts! (is-eq (get status minutes) status-draft) err-invalid-status)
    
    (map-set meeting-minutes
      { minutes-id: minutes-id }
      (merge minutes {
        status: status-published,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (archive-minutes (minutes-id uint))
  (let
    (
      (minutes (unwrap! (map-get? meeting-minutes { minutes-id: minutes-id }) err-not-found))
    )
    (asserts! (is-minutes-recorder minutes-id tx-sender) err-unauthorized)
    
    (map-set meeting-minutes
      { minutes-id: minutes-id }
      (merge minutes {
        status: status-archived,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

