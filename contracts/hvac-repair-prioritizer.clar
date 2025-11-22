;; HVAC Repair Prioritizer
;; Triage HVAC complaints, prioritize seasonal repairs, coordinate maintenance, track completion, and ensure passenger comfort

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-invalid-severity (err u104))
(define-constant err-invalid-season (err u105))
(define-constant err-invalid-issue-type (err u106))
(define-constant err-already-completed (err u107))
(define-constant err-invalid-input (err u108))

;; Issue types
(define-constant issue-heating-failure u1)
(define-constant issue-ac-failure u2)
(define-constant issue-thermostat-malfunction u3)
(define-constant issue-poor-airflow u4)
(define-constant issue-noise u5)

;; Seasons
(define-constant season-winter u1)
(define-constant season-spring u2)
(define-constant season-summer u3)
(define-constant season-fall u4)

;; Severity levels
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)
(define-constant severity-critical u4)

;; Bus status
(define-constant status-operational u1)
(define-constant status-needs-service u2)
(define-constant status-out-of-service u3)

;; Work order status
(define-constant work-order-pending u1)
(define-constant work-order-in-progress u2)
(define-constant work-order-completed u3)
(define-constant work-order-cancelled u4)

;; Data Variables
(define-data-var complaint-counter uint u0)
(define-data-var work-order-counter uint u0)
(define-data-var bus-counter uint u0)
(define-data-var current-season uint season-winter)

;; Data Maps

;; Bus HVAC registry
(define-map bus-hvac-status
  { bus-id: (string-ascii 50) }
  {
    status: uint,
    last-service-date: uint,
    complaint-count: uint,
    total-work-orders: uint,
    registered-at: uint,
    is-active: bool
  }
)

;; HVAC complaints
(define-map hvac-complaints
  { complaint-id: uint }
  {
    bus-id: (string-ascii 50),
    issue-type: uint,
    severity: uint,
    season: uint,
    description: (string-utf8 500),
    reported-by: principal,
    reported-date: uint,
    is-resolved: bool,
    resolved-date: (optional uint)
  }
)

;; Work orders
(define-map work-orders
  { work-order-id: uint }
  {
    complaint-id: uint,
    bus-id: (string-ascii 50),
    priority-score: uint,
    assigned-technician: (optional principal),
    status: uint,
    created-date: uint,
    started-date: (optional uint),
    completed-date: (optional uint),
    verification-notes: (string-utf8 500)
  }
)

;; Technician records
(define-map technician-records
  { technician: principal }
  {
    total-assigned: uint,
    total-completed: uint,
    is-certified: bool,
    registered-date: uint
  }
)

;; Seasonal priority multipliers
(define-map seasonal-factors
  { season: uint, issue-type: uint }
  { multiplier: uint }
)

;; Read-only functions

;; Get bus HVAC status
(define-read-only (get-bus-status (bus-id (string-ascii 50)))
  (ok (map-get? bus-hvac-status { bus-id: bus-id }))
)

;; Get complaint details
(define-read-only (get-complaint (complaint-id uint))
  (ok (map-get? hvac-complaints { complaint-id: complaint-id }))
)

;; Get work order details
(define-read-only (get-work-order (work-order-id uint))
  (ok (map-get? work-orders { work-order-id: work-order-id }))
)

;; Get technician details
(define-read-only (get-technician (technician principal))
  (ok (map-get? technician-records { technician: technician }))
)

;; Get seasonal factor
(define-read-only (get-seasonal-factor (season uint) (issue-type uint))
  (ok (map-get? seasonal-factors { season: season, issue-type: issue-type }))
)

;; Get current season
(define-read-only (get-current-season)
  (ok (var-get current-season))
)

;; Get counters
(define-read-only (get-complaint-counter)
  (ok (var-get complaint-counter))
)

(define-read-only (get-work-order-counter)
  (ok (var-get work-order-counter))
)

;; Calculate priority score
(define-read-only (calculate-priority (severity uint) (season uint) (issue-type uint))
  (let
    (
      (base-score (* severity u10))
      (seasonal-data (map-get? seasonal-factors { season: season, issue-type: issue-type }))
      (multiplier (default-to u10 (get multiplier seasonal-data)))
    )
    (ok (/ (* base-score multiplier) u10))
  )
)

;; Public functions

;; Register bus
(define-public (register-bus (bus-id (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? bus-hvac-status { bus-id: bus-id })) err-invalid-input)
    
    (map-set bus-hvac-status
      { bus-id: bus-id }
      {
        status: status-operational,
        last-service-date: u0,
        complaint-count: u0,
        total-work-orders: u0,
        registered-at: block-height,
        is-active: true
      }
    )
    (var-set bus-counter (+ (var-get bus-counter) u1))
    (ok true)
  )
)

;; Register technician
(define-public (register-technician (technician principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set technician-records
      { technician: technician }
      {
        total-assigned: u0,
        total-completed: u0,
        is-certified: true,
        registered-date: block-height
      }
    )
    (ok true)
  )
)

;; Set seasonal factor
(define-public (set-seasonal-factor (season uint) (issue-type uint) (multiplier uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or (is-eq season season-winter) (or (is-eq season season-spring) (or (is-eq season season-summer) (is-eq season season-fall)))) err-invalid-season)
    (asserts! (<= issue-type issue-noise) err-invalid-issue-type)
    
    (map-set seasonal-factors
      { season: season, issue-type: issue-type }
      { multiplier: multiplier }
    )
    (ok true)
  )
)

;; Update current season
(define-public (update-current-season (new-season uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or (is-eq new-season season-winter) (or (is-eq new-season season-spring) (or (is-eq new-season season-summer) (is-eq new-season season-fall)))) err-invalid-season)
    
    (var-set current-season new-season)
    (ok true)
  )
)

;; Submit complaint
(define-public (submit-complaint
  (bus-id (string-ascii 50))
  (issue-type uint)
  (severity uint)
  (description (string-utf8 500)))
  (let
    (
      (complaint-id (+ (var-get complaint-counter) u1))
      (current-season-val (var-get current-season))
      (bus-data (unwrap! (map-get? bus-hvac-status { bus-id: bus-id }) err-not-found))
    )
    
    ;; Validate inputs
    (asserts! (<= issue-type issue-noise) err-invalid-issue-type)
    (asserts! (<= severity severity-critical) err-invalid-severity)
    (asserts! (>= severity severity-low) err-invalid-severity)
    
    ;; Create complaint
    (map-set hvac-complaints
      { complaint-id: complaint-id }
      {
        bus-id: bus-id,
        issue-type: issue-type,
        severity: severity,
        season: current-season-val,
        description: description,
        reported-by: tx-sender,
        reported-date: block-height,
        is-resolved: false,
        resolved-date: none
      }
    )
    
    ;; Update bus status
    (map-set bus-hvac-status
      { bus-id: bus-id }
      (merge bus-data {
        complaint-count: (+ (get complaint-count bus-data) u1),
        status: (if (is-eq severity severity-critical) status-out-of-service (get status bus-data))
      })
    )
    
    (var-set complaint-counter complaint-id)
    (ok complaint-id)
  )
)

;; Create work order
(define-public (create-work-order
  (complaint-id uint)
  (assigned-technician (optional principal)))
  (let
    (
      (work-order-id (+ (var-get work-order-counter) u1))
      (complaint-data (unwrap! (map-get? hvac-complaints { complaint-id: complaint-id }) err-not-found))
      (bus-data (unwrap! (map-get? bus-hvac-status { bus-id: (get bus-id complaint-data) }) err-not-found))
      (priority (unwrap-panic (calculate-priority (get severity complaint-data) (get season complaint-data) (get issue-type complaint-data))))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get is-resolved complaint-data)) err-already-completed)
    
    ;; Verify technician if assigned
    (match assigned-technician
      tech (asserts! (is-some (map-get? technician-records { technician: tech })) err-not-found)
      true
    )
    
    ;; Create work order
    (map-set work-orders
      { work-order-id: work-order-id }
      {
        complaint-id: complaint-id,
        bus-id: (get bus-id complaint-data),
        priority-score: priority,
        assigned-technician: assigned-technician,
        status: work-order-pending,
        created-date: block-height,
        started-date: none,
        completed-date: none,
        verification-notes: u""
      }
    )
    
    ;; Update bus status
    (map-set bus-hvac-status
      { bus-id: (get bus-id complaint-data) }
      (merge bus-data {
        total-work-orders: (+ (get total-work-orders bus-data) u1),
        status: status-needs-service
      })
    )
    
    ;; Update technician if assigned
    (match assigned-technician
      tech (let
        ((tech-data (unwrap-panic (map-get? technician-records { technician: tech }))))
        (map-set technician-records
          { technician: tech }
          (merge tech-data { total-assigned: (+ (get total-assigned tech-data) u1) })
        )
      )
      true
    )
    
    (var-set work-order-counter work-order-id)
    (ok work-order-id)
  )
)

;; Start work order
(define-public (start-work-order (work-order-id uint))
  (let
    (
      (work-order-data (unwrap! (map-get? work-orders { work-order-id: work-order-id }) err-not-found))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status work-order-data) work-order-pending) err-invalid-status)
    
    (map-set work-orders
      { work-order-id: work-order-id }
      (merge work-order-data {
        status: work-order-in-progress,
        started-date: (some block-height)
      })
    )
    (ok true)
  )
)

;; Complete work order
(define-public (complete-work-order
  (work-order-id uint)
  (verification-notes (string-utf8 500)))
  (let
    (
      (work-order-data (unwrap! (map-get? work-orders { work-order-id: work-order-id }) err-not-found))
      (complaint-data (unwrap! (map-get? hvac-complaints { complaint-id: (get complaint-id work-order-data) }) err-not-found))
      (bus-data (unwrap! (map-get? bus-hvac-status { bus-id: (get bus-id work-order-data) }) err-not-found))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status work-order-data) work-order-in-progress) err-invalid-status)
    
    ;; Update work order
    (map-set work-orders
      { work-order-id: work-order-id }
      (merge work-order-data {
        status: work-order-completed,
        completed-date: (some block-height),
        verification-notes: verification-notes
      })
    )
    
    ;; Resolve complaint
    (map-set hvac-complaints
      { complaint-id: (get complaint-id work-order-data) }
      (merge complaint-data {
        is-resolved: true,
        resolved-date: (some block-height)
      })
    )
    
    ;; Update bus status
    (map-set bus-hvac-status
      { bus-id: (get bus-id work-order-data) }
      (merge bus-data {
        status: status-operational,
        last-service-date: block-height
      })
    )
    
    ;; Update technician stats
    (match (get assigned-technician work-order-data)
      tech (let
        ((tech-data (unwrap-panic (map-get? technician-records { technician: tech }))))
        (map-set technician-records
          { technician: tech }
          (merge tech-data { total-completed: (+ (get total-completed tech-data) u1) })
        )
      )
      true
    )
    
    (ok true)
  )
)

;; Assign technician to work order
(define-public (assign-technician (work-order-id uint) (technician principal))
  (let
    (
      (work-order-data (unwrap! (map-get? work-orders { work-order-id: work-order-id }) err-not-found))
      (tech-data (unwrap! (map-get? technician-records { technician: technician }) err-not-found))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get is-certified tech-data) err-unauthorized)
    (asserts! (not (is-eq (get status work-order-data) work-order-completed)) err-already-completed)
    
    (map-set work-orders
      { work-order-id: work-order-id }
      (merge work-order-data { assigned-technician: (some technician) })
    )
    
    (map-set technician-records
      { technician: technician }
      (merge tech-data { total-assigned: (+ (get total-assigned tech-data) u1) })
    )
    
    (ok true)
  )
)

;; Update bus status
(define-public (update-bus-status (bus-id (string-ascii 50)) (new-status uint))
  (let
    (
      (bus-data (unwrap! (map-get? bus-hvac-status { bus-id: bus-id }) err-not-found))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or (is-eq new-status status-operational) (or (is-eq new-status status-needs-service) (is-eq new-status status-out-of-service))) err-invalid-status)
    
    (map-set bus-hvac-status
      { bus-id: bus-id }
      (merge bus-data { status: new-status })
    )
    (ok true)
  )
)

;; Cancel work order
(define-public (cancel-work-order (work-order-id uint))
  (let
    (
      (work-order-data (unwrap! (map-get? work-orders { work-order-id: work-order-id }) err-not-found))
    )
    
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq (get status work-order-data) work-order-completed)) err-already-completed)
    
    (map-set work-orders
      { work-order-id: work-order-id }
      (merge work-order-data { status: work-order-cancelled })
    )
    (ok true)
  )
)

