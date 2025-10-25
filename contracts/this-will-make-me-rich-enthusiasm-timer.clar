;; this-will-make-me-rich-enthusiasm-timer
;; Tracks motivation lifespan from idea to 3am reality check

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-enthusiasm (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-project-archived (err u105))

;; Enthusiasm levels (0-100)
(define-constant enthusiasm-max u100)
(define-constant enthusiasm-min u0)
(define-constant reality-check-threshold u30)

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var total-reality-checks uint u0)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    initial-enthusiasm: uint,
    current-enthusiasm: uint,
    created-at: uint,
    last-updated: uint,
    reality-checks: uint,
    status: (string-ascii 20)
  }
)

(define-map user-projects
  { owner: principal, index: uint }
  { project-id: uint }
)

(define-map user-project-count
  { owner: principal }
  { count: uint }
)

(define-map enthusiasm-logs
  { project-id: uint, log-index: uint }
  {
    enthusiasm-level: uint,
    timestamp: uint,
    note: (string-ascii 200)
  }
)

(define-map enthusiasm-log-count
  { project-id: uint }
  { count: uint }
)

;; Private Functions
(define-private (calculate-decay (hours-passed uint))
  (if (> hours-passed u168) ;; 1 week
    u10
    (if (> hours-passed u72) ;; 3 days
      u5
      (if (> hours-passed u24) ;; 1 day
        u2
        u0
      )
    )
  )
)

(define-private (get-time-passed (created-at uint) (current-time uint))
  (if (>= current-time created-at)
    (- current-time created-at)
    u0
  )
)

;; Read Only Functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-user-project-count (user principal))
  (default-to { count: u0 }
    (map-get? user-project-count { owner: user })
  )
)

(define-read-only (get-user-project-at-index (user principal) (index uint))
  (map-get? user-projects { owner: user, index: index })
)

(define-read-only (get-enthusiasm-log (project-id uint) (log-index uint))
  (map-get? enthusiasm-logs { project-id: project-id, log-index: log-index })
)

(define-read-only (get-enthusiasm-log-count (project-id uint))
  (default-to { count: u0 }
    (map-get? enthusiasm-log-count { project-id: project-id })
  )
)

(define-read-only (get-project-counter)
  (var-get project-counter)
)

(define-read-only (get-total-reality-checks)
  (var-get total-reality-checks)
)

(define-read-only (calculate-current-enthusiasm (project-id uint) (current-time uint))
  (match (get-project project-id)
    project
    (let
      (
        (time-passed (get-time-passed (get created-at project) current-time))
        (decay (calculate-decay time-passed))
        (current (get current-enthusiasm project))
      )
      (ok (if (>= current decay) (- current decay) u0))
    )
    err-not-found
  )
)

;; Public Functions
(define-public (register-project (name (string-ascii 100)) (description (string-ascii 500)) (initial-enthusiasm uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (user-count (get count (get-user-project-count tx-sender)))
    )
    (asserts! (and (>= initial-enthusiasm enthusiasm-min) (<= initial-enthusiasm enthusiasm-max)) err-invalid-enthusiasm)
    (map-set projects
      { project-id: project-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        initial-enthusiasm: initial-enthusiasm,
        current-enthusiasm: initial-enthusiasm,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        reality-checks: u0,
        status: "active"
      }
    )
    (map-set user-projects
      { owner: tx-sender, index: user-count }
      { project-id: project-id }
    )
    (map-set user-project-count
      { owner: tx-sender }
      { count: (+ user-count u1) }
    )
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (update-enthusiasm (project-id uint) (new-enthusiasm uint) (note (string-ascii 200)))
  (let
    (
      (project (unwrap! (get-project project-id) err-not-found))
      (log-count (get count (get-enthusiasm-log-count project-id)))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (and (>= new-enthusiasm enthusiasm-min) (<= new-enthusiasm enthusiasm-max)) err-invalid-enthusiasm)
    (asserts! (is-eq (get status project) "active") err-project-archived)
    (map-set projects
      { project-id: project-id }
      (merge project {
        current-enthusiasm: new-enthusiasm,
        last-updated: stacks-block-height
      })
    )
    (map-set enthusiasm-logs
      { project-id: project-id, log-index: log-count }
      {
        enthusiasm-level: new-enthusiasm,
        timestamp: stacks-block-height,
        note: note
      }
    )
    (map-set enthusiasm-log-count
      { project-id: project-id }
      { count: (+ log-count u1) }
    )
    (ok true)
  )
)

(define-public (trigger-reality-check (project-id uint))
  (let
    (
      (project (unwrap! (get-project project-id) err-not-found))
      (current-checks (get reality-checks project))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (is-eq (get status project) "active") err-project-archived)
    (map-set projects
      { project-id: project-id }
      (merge project {
        reality-checks: (+ current-checks u1),
        last-updated: stacks-block-height
      })
    )
    (var-set total-reality-checks (+ (var-get total-reality-checks) u1))
    (ok (+ current-checks u1))
  )
)

(define-public (archive-project (project-id uint))
  (let
    (
      (project (unwrap! (get-project project-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: "archived",
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (reactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (get-project project-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (is-eq (get status project) "archived") err-not-found)
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: "active",
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

;; title: this-will-make-me-rich-enthusiasm-timer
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

