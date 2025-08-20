;; Apprenticeship Manager Contract
;; Manages apprenticeship programs, placements, and progress tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-APPRENTICESHIP-NOT-FOUND (err u201))
(define-constant ERR-APPRENTICESHIP-EXISTS (err u202))
(define-constant ERR-INVALID-INPUT (err u203))
(define-constant ERR-ALREADY-APPLIED (err u204))
(define-constant ERR-NOT-ELIGIBLE (err u205))
(define-constant ERR-PROGRAM-FULL (err u206))

;; Data Variables
(define-data-var next-apprenticeship-id uint u1)
(define-data-var next-application-id uint u1)

;; Data Maps
(define-map apprenticeships
  { apprenticeship-id: uint }
  {
    employer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    trade: (string-ascii 50),
    duration-months: uint,
    wage-per-hour: uint,
    max-apprentices: uint,
    current-apprentices: uint,
    requirements: (list 5 (string-ascii 50)),
    status: (string-ascii 20),
    created-date: uint,
    start-date: uint,
    location: (string-ascii 100)
  }
)

(define-map applications
  { application-id: uint }
  {
    apprenticeship-id: uint,
    student-id: uint,
    student-wallet: principal,
    application-date: uint,
    status: (string-ascii 20),
    cover-letter: (string-ascii 1000),
    relevant-skills: (list 5 (string-ascii 30))
  }
)

(define-map apprentice-progress
  { apprenticeship-id: uint, student-id: uint }
  {
    start-date: uint,
    current-phase: uint,
    total-phases: uint,
    hours-completed: uint,
    total-hours-required: uint,
    supervisor: principal,
    performance-rating: uint,
    milestones: (list 10 (string-ascii 100)),
    completed-milestones: uint
  }
)

(define-map student-applications
  { student-id: uint, apprenticeship-id: uint }
  { application-id: uint }
)

;; Public Functions

;; Create new apprenticeship program
(define-public (create-apprenticeship
  (title (string-ascii 100))
  (description (string-ascii 500))
  (trade (string-ascii 50))
  (duration-months uint)
  (wage-per-hour uint)
  (max-apprentices uint)
  (start-date uint)
  (location (string-ascii 100))
  (requirements (list 5 (string-ascii 50))))
  (let ((apprenticeship-id (var-get next-apprenticeship-id)))
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len trade) u0) ERR-INVALID-INPUT)
    (asserts! (> duration-months u0) ERR-INVALID-INPUT)
    (asserts! (> max-apprentices u0) ERR-INVALID-INPUT)
    (asserts! (>= start-date block-height) ERR-INVALID-INPUT)

    (map-set apprenticeships
      { apprenticeship-id: apprenticeship-id }
      {
        employer: tx-sender,
        title: title,
        description: description,
        trade: trade,
        duration-months: duration-months,
        wage-per-hour: wage-per-hour,
        max-apprentices: max-apprentices,
        current-apprentices: u0,
        requirements: requirements,
        status: "open",
        created-date: block-height,
        start-date: start-date,
        location: location
      }
    )

    (var-set next-apprenticeship-id (+ apprenticeship-id u1))
    (ok apprenticeship-id)
  )
)

;; Apply for apprenticeship
(define-public (apply-for-apprenticeship
  (apprenticeship-id uint)
  (student-id uint)
  (cover-letter (string-ascii 1000))
  (relevant-skills (list 5 (string-ascii 30))))
  (let ((apprenticeship (unwrap! (map-get? apprenticeships { apprenticeship-id: apprenticeship-id }) ERR-APPRENTICESHIP-NOT-FOUND))
        (application-id (var-get next-application-id)))
    (asserts! (is-eq (get status apprenticeship) "open") ERR-NOT-ELIGIBLE)
    (asserts! (< (get current-apprentices apprenticeship) (get max-apprentices apprenticeship)) ERR-PROGRAM-FULL)
    (asserts! (is-none (map-get? student-applications { student-id: student-id, apprenticeship-id: apprenticeship-id })) ERR-ALREADY-APPLIED)

    (map-set applications
      { application-id: application-id }
      {
        apprenticeship-id: apprenticeship-id,
        student-id: student-id,
        student-wallet: tx-sender,
        application-date: block-height,
        status: "pending",
        cover-letter: cover-letter,
        relevant-skills: relevant-skills
      }
    )

    (map-set student-applications
      { student-id: student-id, apprenticeship-id: apprenticeship-id }
      { application-id: application-id }
    )

    (var-set next-application-id (+ application-id u1))
    (ok application-id)
  )
)

;; Accept apprentice application
(define-public (accept-application
  (application-id uint))
  (let ((application (unwrap! (map-get? applications { application-id: application-id }) ERR-APPRENTICESHIP-NOT-FOUND))
        (apprenticeship (unwrap! (map-get? apprenticeships { apprenticeship-id: (get apprenticeship-id application) }) ERR-APPRENTICESHIP-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get employer apprenticeship)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application) "pending") ERR-INVALID-INPUT)
    (asserts! (< (get current-apprentices apprenticeship) (get max-apprentices apprenticeship)) ERR-PROGRAM-FULL)

    ;; Update application status
    (map-set applications
      { application-id: application-id }
      (merge application { status: "accepted" })
    )

    ;; Update apprenticeship current count
    (map-set apprenticeships
      { apprenticeship-id: (get apprenticeship-id application) }
      (merge apprenticeship { current-apprentices: (+ (get current-apprentices apprenticeship) u1) })
    )

    ;; Initialize progress tracking
    (map-set apprentice-progress
      { apprenticeship-id: (get apprenticeship-id application), student-id: (get student-id application) }
      {
        start-date: block-height,
        current-phase: u1,
        total-phases: u4,
        hours-completed: u0,
        total-hours-required: (* (get duration-months apprenticeship) u160),
        supervisor: tx-sender,
        performance-rating: u0,
        milestones: (list),
        completed-milestones: u0
      }
    )

    (ok true)
  )
)

;; Update apprentice progress
(define-public (update-apprentice-progress
  (apprenticeship-id uint)
  (student-id uint)
  (hours-completed uint)
  (current-phase uint)
  (performance-rating uint)
  (milestone (string-ascii 100)))
  (let ((progress (unwrap! (map-get? apprentice-progress { apprenticeship-id: apprenticeship-id, student-id: student-id }) ERR-APPRENTICESHIP-NOT-FOUND))
        (apprenticeship (unwrap! (map-get? apprenticeships { apprenticeship-id: apprenticeship-id }) ERR-APPRENTICESHIP-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get employer apprenticeship)) ERR-NOT-AUTHORIZED)
    (asserts! (<= performance-rating u10) ERR-INVALID-INPUT)
    (asserts! (<= current-phase (get total-phases progress)) ERR-INVALID-INPUT)

    (let ((current-milestones (get milestones progress)))
      (map-set apprentice-progress
        { apprenticeship-id: apprenticeship-id, student-id: student-id }
        (merge progress {
          hours-completed: hours-completed,
          current-phase: current-phase,
          performance-rating: performance-rating,
          milestones: (unwrap! (as-max-len? (append current-milestones milestone) u10) ERR-INVALID-INPUT),
          completed-milestones: (+ (get completed-milestones progress) u1)
        })
      )
    )
    (ok true)
  )
)

;; Complete apprenticeship
(define-public (complete-apprenticeship
  (apprenticeship-id uint)
  (student-id uint)
  (final-rating uint))
  (let ((progress (unwrap! (map-get? apprentice-progress { apprenticeship-id: apprenticeship-id, student-id: student-id }) ERR-APPRENTICESHIP-NOT-FOUND))
        (apprenticeship (unwrap! (map-get? apprenticeships { apprenticeship-id: apprenticeship-id }) ERR-APPRENTICESHIP-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get employer apprenticeship)) ERR-NOT-AUTHORIZED)
    (asserts! (<= final-rating u10) ERR-INVALID-INPUT)
    (asserts! (>= final-rating u6) ERR-INVALID-INPUT)

    (map-set apprentice-progress
      { apprenticeship-id: apprenticeship-id, student-id: student-id }
      (merge progress {
        current-phase: (get total-phases progress),
        performance-rating: final-rating,
        hours-completed: (get total-hours-required progress)
      })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get apprenticeship details
(define-read-only (get-apprenticeship (apprenticeship-id uint))
  (map-get? apprenticeships { apprenticeship-id: apprenticeship-id })
)

;; Get application details
(define-read-only (get-application (application-id uint))
  (map-get? applications { application-id: application-id })
)

;; Get apprentice progress
(define-read-only (get-apprentice-progress (apprenticeship-id uint) (student-id uint))
  (map-get? apprentice-progress { apprenticeship-id: apprenticeship-id, student-id: student-id })
)

;; Get student application for specific apprenticeship
(define-read-only (get-student-application (student-id uint) (apprenticeship-id uint))
  (map-get? student-applications { student-id: student-id, apprenticeship-id: apprenticeship-id })
)

;; Check if apprenticeship is available
(define-read-only (is-apprenticeship-available (apprenticeship-id uint))
  (match (map-get? apprenticeships { apprenticeship-id: apprenticeship-id })
    apprenticeship (and
      (is-eq (get status apprenticeship) "open")
      (< (get current-apprentices apprenticeship) (get max-apprentices apprenticeship))
    )
    false
  )
)
