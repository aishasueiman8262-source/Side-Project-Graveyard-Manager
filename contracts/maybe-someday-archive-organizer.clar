;; maybe-someday-archive-organizer
;; Moves projects to 'definitely-never' folder with dignity

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-archived (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-status (err u204))
(define-constant err-invalid-category (err u205))

;; Archive Categories
(define-constant category-maybe-someday "maybe-someday")
(define-constant category-definitely-never "definitely-never")
(define-constant category-revisit-later "revisit-later")
(define-constant category-learning-experience "learning-experience")

;; Data Variables
(define-data-var archive-counter uint u0)
(define-data-var total-archived uint u0)
(define-data-var total-restored uint u0)

;; Data Maps
(define-map archived-projects
  { archive-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 100),
    original-description: (string-ascii 500),
    archive-reason: (string-ascii 500),
    category: (string-ascii 30),
    archived-at: uint,
    last-updated: uint,
    status: (string-ascii 20),
    metadata: (string-ascii 200)
  }
)

(define-map user-archives
  { owner: principal, index: uint }
  { archive-id: uint }
)

(define-map user-archive-count
  { owner: principal }
  { count: uint }
)

(define-map archive-notes
  { archive-id: uint, note-index: uint }
  {
    note: (string-ascii 500),
    timestamp: uint,
    note-type: (string-ascii 20)
  }
)

(define-map archive-note-count
  { archive-id: uint }
  { count: uint }
)

(define-map category-stats
  { category: (string-ascii 30) }
  { count: uint }
)

;; Private Functions
(define-private (is-valid-category (category (string-ascii 30)))
  (or
    (is-eq category category-maybe-someday)
    (or
      (is-eq category category-definitely-never)
      (or
        (is-eq category category-revisit-later)
        (is-eq category category-learning-experience)
      )
    )
  )
)

(define-private (increment-category-count (category (string-ascii 30)))
  (let
    (
      (current-count (get count (default-to { count: u0 } (map-get? category-stats { category: category }))))
    )
    (map-set category-stats
      { category: category }
      { count: (+ current-count u1) }
    )
  )
)

(define-private (decrement-category-count (category (string-ascii 30)))
  (let
    (
      (current-count (get count (default-to { count: u0 } (map-get? category-stats { category: category }))))
    )
    (if (> current-count u0)
      (map-set category-stats
        { category: category }
        { count: (- current-count u1) }
      )
      false
    )
  )
)

;; Read Only Functions
(define-read-only (get-archived-project (archive-id uint))
  (map-get? archived-projects { archive-id: archive-id })
)

(define-read-only (get-user-archive-count (user principal))
  (default-to { count: u0 }
    (map-get? user-archive-count { owner: user })
  )
)

(define-read-only (get-user-archive-at-index (user principal) (index uint))
  (map-get? user-archives { owner: user, index: index })
)

(define-read-only (get-archive-note (archive-id uint) (note-index uint))
  (map-get? archive-notes { archive-id: archive-id, note-index: note-index })
)

(define-read-only (get-archive-note-count (archive-id uint))
  (default-to { count: u0 }
    (map-get? archive-note-count { archive-id: archive-id })
  )
)

(define-read-only (get-archive-counter)
  (var-get archive-counter)
)

(define-read-only (get-total-archived)
  (var-get total-archived)
)

(define-read-only (get-total-restored)
  (var-get total-restored)
)

(define-read-only (get-category-count (category (string-ascii 30)))
  (default-to { count: u0 }
    (map-get? category-stats { category: category })
  )
)

;; Public Functions
(define-public (archive-project
    (project-name (string-ascii 100))
    (description (string-ascii 500))
    (reason (string-ascii 500))
    (category (string-ascii 30))
    (metadata (string-ascii 200))
  )
  (let
    (
      (archive-id (+ (var-get archive-counter) u1))
      (user-count (get count (get-user-archive-count tx-sender)))
    )
    (asserts! (is-valid-category category) err-invalid-category)
    (map-set archived-projects
      { archive-id: archive-id }
      {
        owner: tx-sender,
        project-name: project-name,
        original-description: description,
        archive-reason: reason,
        category: category,
        archived-at: stacks-block-height,
        last-updated: stacks-block-height,
        status: "archived",
        metadata: metadata
      }
    )
    (map-set user-archives
      { owner: tx-sender, index: user-count }
      { archive-id: archive-id }
    )
    (map-set user-archive-count
      { owner: tx-sender }
      { count: (+ user-count u1) }
    )
    (increment-category-count category)
    (var-set archive-counter archive-id)
    (var-set total-archived (+ (var-get total-archived) u1))
    (ok archive-id)
  )
)

(define-public (add-note (archive-id uint) (note (string-ascii 500)) (note-type (string-ascii 20)))
  (let
    (
      (archive (unwrap! (get-archived-project archive-id) err-not-found))
      (note-count (get count (get-archive-note-count archive-id)))
    )
    (asserts! (is-eq tx-sender (get owner archive)) err-unauthorized)
    (map-set archive-notes
      { archive-id: archive-id, note-index: note-count }
      {
        note: note,
        timestamp: stacks-block-height,
        note-type: note-type
      }
    )
    (map-set archive-note-count
      { archive-id: archive-id }
      { count: (+ note-count u1) }
    )
    (ok note-count)
  )
)

(define-public (update-category (archive-id uint) (new-category (string-ascii 30)))
  (let
    (
      (archive (unwrap! (get-archived-project archive-id) err-not-found))
      (old-category (get category archive))
    )
    (asserts! (is-eq tx-sender (get owner archive)) err-unauthorized)
    (asserts! (is-valid-category new-category) err-invalid-category)
    (decrement-category-count old-category)
    (increment-category-count new-category)
    (map-set archived-projects
      { archive-id: archive-id }
      (merge archive {
        category: new-category,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (restore-project (archive-id uint))
  (let
    (
      (archive (unwrap! (get-archived-project archive-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner archive)) err-unauthorized)
    (asserts! (is-eq (get status archive) "archived") err-invalid-status)
    (decrement-category-count (get category archive))
    (map-set archived-projects
      { archive-id: archive-id }
      (merge archive {
        status: "restored",
        last-updated: stacks-block-height
      })
    )
    (var-set total-restored (+ (var-get total-restored) u1))
    (ok true)
  )
)

(define-public (permanently-delete (archive-id uint))
  (let
    (
      (archive (unwrap! (get-archived-project archive-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner archive)) err-unauthorized)
    (decrement-category-count (get category archive))
    (map-set archived-projects
      { archive-id: archive-id }
      (merge archive {
        status: "deleted",
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (update-metadata (archive-id uint) (new-metadata (string-ascii 200)))
  (let
    (
      (archive (unwrap! (get-archived-project archive-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner archive)) err-unauthorized)
    (map-set archived-projects
      { archive-id: archive-id }
      (merge archive {
        metadata: new-metadata,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

;; title: maybe-someday-archive-organizer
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

