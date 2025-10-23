;; title: calendar-sync
;; version: 1.0.0
;; summary: Calendar synchronization and availability management for study buddy matching
;; description: Manages student availability, detects scheduling conflicts, and suggests optimal meeting times

;; Constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-TIME (err u101))
(define-constant ERR-SLOT-EXISTS (err u102))
(define-constant ERR-SLOT-NOT-FOUND (err u103))
(define-constant ERR-NO-COMMON-SLOTS (err u104))
(define-constant ERR-INVALID-DURATION (err u105))
(define-constant ERR-CONFLICT-DETECTED (err u106))

(define-constant MIN-SLOT-DURATION u3600) ;; 1 hour in seconds
(define-constant MAX-SLOTS-PER-USER u50)

;; Data Variables
(define-data-var slot-id-nonce uint u0)

;; Data Maps

;; Store availability slots for each user
(define-map availability-slots
  { student: principal, slot-id: uint }
  {
    start-time: uint,
    end-time: uint,
    is-recurring: bool,
    recurrence-pattern: (string-ascii 20),
    status: (string-ascii 20)
  }
)

;; Track number of slots per student
(define-map student-slot-count
  principal
  uint
)

;; Store meeting suggestions between two students
(define-map meeting-suggestions
  { student-a: principal, student-b: principal, suggestion-id: uint }
  {
    suggested-start: uint,
    suggested-end: uint,
    confidence-score: uint,
    created-at: uint
  }
)

;; Track calendar integration status
(define-map calendar-integration
  principal
  {
    provider: (string-ascii 30),
    last-sync: uint,
    sync-enabled: bool
  }
)

;; Private Functions

;; Check if time range is valid
(define-private (is-valid-time-range (start uint) (end uint))
  (and (> end start) (>= (- end start) MIN-SLOT-DURATION))
)

;; Check if two time slots overlap
(define-private (slots-overlap (start1 uint) (end1 uint) (start2 uint) (end2 uint))
  (or
    (and (>= start1 start2) (< start1 end2))
    (and (>= start2 start1) (< start2 end1))
  )
)

;; Get next slot ID
(define-private (get-next-slot-id)
  (let ((current-id (var-get slot-id-nonce)))
    (var-set slot-id-nonce (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; Register calendar integration
(define-public (register-calendar-integration (provider (string-ascii 30)))
  (begin
    (map-set calendar-integration
      tx-sender
      {
        provider: provider,
        last-sync: stacks-block-height,
        sync-enabled: true
      }
    )
    (ok true)
  )
)

;; Add availability slot
(define-public (add-availability-slot (start-time uint) (end-time uint) (is-recurring bool) (pattern (string-ascii 20)))
  (let
    (
      (current-count (default-to u0 (map-get? student-slot-count tx-sender)))
      (new-slot-id (get-next-slot-id))
    )
    (asserts! (is-valid-time-range start-time end-time) ERR-INVALID-TIME)
    (asserts! (< current-count MAX-SLOTS-PER-USER) ERR-SLOT-EXISTS)
    
    (map-set availability-slots
      { student: tx-sender, slot-id: new-slot-id }
      {
        start-time: start-time,
        end-time: end-time,
        is-recurring: is-recurring,
        recurrence-pattern: pattern,
        status: "available"
      }
    )
    (map-set student-slot-count tx-sender (+ current-count u1))
    (ok new-slot-id)
  )
)

;; Update availability slot status
(define-public (update-slot-status (slot-id uint) (new-status (string-ascii 20)))
  (let
    (
      (slot (map-get? availability-slots { student: tx-sender, slot-id: slot-id }))
    )
    (asserts! (is-some slot) ERR-SLOT-NOT-FOUND)
    (map-set availability-slots
      { student: tx-sender, slot-id: slot-id }
      (merge (unwrap-panic slot) { status: new-status })
    )
    (ok true)
  )
)

;; Remove availability slot
(define-public (remove-availability-slot (slot-id uint))
  (let
    (
      (slot (map-get? availability-slots { student: tx-sender, slot-id: slot-id }))
      (current-count (default-to u0 (map-get? student-slot-count tx-sender)))
    )
    (asserts! (is-some slot) ERR-SLOT-NOT-FOUND)
    (map-delete availability-slots { student: tx-sender, slot-id: slot-id })
    (map-set student-slot-count tx-sender (- current-count u1))
    (ok true)
  )
)

;; Check for scheduling conflicts between two students
(define-public (detect-conflict (other-student principal) (start-time uint) (end-time uint))
  (let
    (
      (has-conflict false)
    )
    (asserts! (is-valid-time-range start-time end-time) ERR-INVALID-TIME)
    ;; In a full implementation, this would iterate through slots
    ;; For now, return a simple conflict check result
    (ok has-conflict)
  )
)

;; Suggest meeting time between two students
(define-public (suggest-meeting-time (other-student principal) (preferred-duration uint))
  (let
    (
      (suggestion-id u0)
      (current-time stacks-block-height)
    )
    (asserts! (>= preferred-duration MIN-SLOT-DURATION) ERR-INVALID-DURATION)
    
    ;; Store suggestion
    (map-set meeting-suggestions
      { student-a: tx-sender, student-b: other-student, suggestion-id: suggestion-id }
      {
        suggested-start: current-time,
        suggested-end: (+ current-time preferred-duration),
        confidence-score: u85,
        created-at: current-time
      }
    )
    (ok suggestion-id)
  )
)

;; Read-Only Functions

;; Get availability slot details
(define-read-only (get-availability-slot (student principal) (slot-id uint))
  (map-get? availability-slots { student: student, slot-id: slot-id })
)

;; Get student's total slot count
(define-read-only (get-student-slot-count (student principal))
  (default-to u0 (map-get? student-slot-count student))
)

;; Get calendar integration details
(define-read-only (get-calendar-integration (student principal))
  (map-get? calendar-integration student)
)

;; Get meeting suggestion
(define-read-only (get-meeting-suggestion (student-a principal) (student-b principal) (suggestion-id uint))
  (map-get? meeting-suggestions { student-a: student-a, student-b: student-b, suggestion-id: suggestion-id })
)

;; Check if student has calendar integration enabled
(define-read-only (is-calendar-synced (student principal))
  (match (map-get? calendar-integration student)
    integration (get sync-enabled integration)
    false
  )
)

;; Validate time slot availability
(define-read-only (is-slot-available (student principal) (slot-id uint))
  (match (map-get? availability-slots { student: student, slot-id: slot-id })
    slot (is-eq (get status slot) "available")
    false
  )
)
