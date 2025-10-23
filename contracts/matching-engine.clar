;; title: matching-engine
;; version: 1.0.0
;; summary: Student matching algorithm for study buddy pairing
;; description: Pairs students based on courses, timezone, preferences, and ratings for optimal study partnerships

;; Constants
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-ALREADY-REGISTERED (err u201))
(define-constant ERR-NOT-REGISTERED (err u202))
(define-constant ERR-INVALID-RATING (err u203))
(define-constant ERR-SELF-RATING (err u204))
(define-constant ERR-NO-MATCHES (err u205))
(define-constant ERR-INVALID-PREFERENCE (err u206))

(define-constant MAX-COURSES u10)
(define-constant MAX-RATING u5)
(define-constant MIN-RATING u1)
(define-constant MATCH-THRESHOLD u60)

;; Data Variables
(define-data-var total-students uint u0)
(define-data-var match-id-nonce uint u0)

;; Data Maps

;; Student profile information
(define-map student-profiles
  principal
  {
    courses: (list 10 (string-ascii 50)),
    timezone: (string-ascii 20),
    learning-style: (string-ascii 30),
    availability-score: uint,
    total-sessions: uint,
    average-rating: uint,
    is-active: bool,
    joined-at: uint
  }
)

;; Course enrollment tracking
(define-map course-students
  (string-ascii 50)
  (list 100 principal)
)

;; Student ratings given by peers
(define-map student-ratings
  { rater: principal, rated: principal }
  {
    rating: uint,
    feedback: (string-ascii 200),
    session-date: uint
  }
)

;; Match history between students
(define-map match-history
  { student-a: principal, student-b: principal }
  {
    match-score: uint,
    matched-at: uint,
    sessions-completed: uint,
    status: (string-ascii 20)
  }
)

;; Study preferences
(define-map study-preferences
  principal
  {
    preferred-session-length: uint,
    group-size-preference: uint,
    communication-method: (string-ascii 30),
    study-frequency: (string-ascii 20)
  }
)

;; Private Functions

;; Calculate match score between two students (simplified)
(define-private (calculate-match-score (student-a principal) (student-b principal))
  (let
    (
      (profile-a (unwrap! (map-get? student-profiles student-a) u0))
      (profile-b (unwrap! (map-get? student-profiles student-b) u0))
    )
    ;; Simple scoring: if same timezone and learning style, give high score
    (if (and 
          (is-eq (get timezone profile-a) (get timezone profile-b))
          (is-eq (get learning-style profile-a) (get learning-style profile-b)))
      u85
      u45
    )
  )
)

;; Check if two students share any courses
(define-private (have-common-courses (courses-a (list 10 (string-ascii 50))) (courses-b (list 10 (string-ascii 50))))
  ;; Simplified: return true for now
  ;; Full implementation would iterate through lists
  true
)

;; Get next match ID
(define-private (get-next-match-id)
  (let ((current-id (var-get match-id-nonce)))
    (var-set match-id-nonce (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; Register a new student profile
(define-public (register-student 
    (courses (list 10 (string-ascii 50))) 
    (timezone (string-ascii 20)) 
    (learning-style (string-ascii 30)))
  (let
    (
      (existing-profile (map-get? student-profiles tx-sender))
    )
    (asserts! (is-none existing-profile) ERR-ALREADY-REGISTERED)
    
    (map-set student-profiles
      tx-sender
      {
        courses: courses,
        timezone: timezone,
        learning-style: learning-style,
        availability-score: u80,
        total-sessions: u0,
        average-rating: u0,
        is-active: true,
        joined-at: stacks-block-height
      }
    )
    (var-set total-students (+ (var-get total-students) u1))
    (ok true)
  )
)

;; Update student courses
(define-public (update-courses (new-courses (list 10 (string-ascii 50))))
  (let
    (
      (profile (unwrap! (map-get? student-profiles tx-sender) ERR-NOT-REGISTERED))
    )
    (map-set student-profiles
      tx-sender
      (merge profile { courses: new-courses })
    )
    (ok true)
  )
)

;; Update student learning style
(define-public (update-learning-style (new-style (string-ascii 30)))
  (let
    (
      (profile (unwrap! (map-get? student-profiles tx-sender) ERR-NOT-REGISTERED))
    )
    (map-set student-profiles
      tx-sender
      (merge profile { learning-style: new-style })
    )
    (ok true)
  )
)

;; Set study preferences
(define-public (set-study-preferences 
    (session-length uint) 
    (group-size uint) 
    (comm-method (string-ascii 30))
    (frequency (string-ascii 20)))
  (begin
    (asserts! (is-some (map-get? student-profiles tx-sender)) ERR-NOT-REGISTERED)
    
    (map-set study-preferences
      tx-sender
      {
        preferred-session-length: session-length,
        group-size-preference: group-size,
        communication-method: comm-method,
        study-frequency: frequency
      }
    )
    (ok true)
  )
)

;; Rate another student
(define-public (rate-student (student principal) (rating uint) (feedback (string-ascii 200)))
  (begin
    (asserts! (not (is-eq tx-sender student)) ERR-SELF-RATING)
    (asserts! (and (>= rating MIN-RATING) (<= rating MAX-RATING)) ERR-INVALID-RATING)
    (asserts! (is-some (map-get? student-profiles student)) ERR-NOT-REGISTERED)
    
    (map-set student-ratings
      { rater: tx-sender, rated: student }
      {
        rating: rating,
        feedback: feedback,
        session-date: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Create a match between two students
(define-public (create-match (other-student principal))
  (let
    (
      (score (calculate-match-score tx-sender other-student))
    )
    (asserts! (is-some (map-get? student-profiles tx-sender)) ERR-NOT-REGISTERED)
    (asserts! (is-some (map-get? student-profiles other-student)) ERR-NOT-REGISTERED)
    (asserts! (>= score MATCH-THRESHOLD) ERR-NO-MATCHES)
    
    (map-set match-history
      { student-a: tx-sender, student-b: other-student }
      {
        match-score: score,
        matched-at: stacks-block-height,
        sessions-completed: u0,
        status: "active"
      }
    )
    (ok score)
  )
)

;; Update match status
(define-public (update-match-status (other-student principal) (new-status (string-ascii 20)))
  (let
    (
      (match (unwrap! (map-get? match-history { student-a: tx-sender, student-b: other-student }) ERR-NO-MATCHES))
    )
    (map-set match-history
      { student-a: tx-sender, student-b: other-student }
      (merge match { status: new-status })
    )
    (ok true)
  )
)

;; Increment completed sessions
(define-public (complete-session (other-student principal))
  (let
    (
      (match (unwrap! (map-get? match-history { student-a: tx-sender, student-b: other-student }) ERR-NO-MATCHES))
      (current-sessions (get sessions-completed match))
    )
    (map-set match-history
      { student-a: tx-sender, student-b: other-student }
      (merge match { sessions-completed: (+ current-sessions u1) })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get student profile
(define-read-only (get-student-profile (student principal))
  (map-get? student-profiles student)
)

;; Get study preferences
(define-read-only (get-study-preferences (student principal))
  (map-get? study-preferences student)
)

;; Get rating given by one student to another
(define-read-only (get-student-rating (rater principal) (rated principal))
  (map-get? student-ratings { rater: rater, rated: rated })
)

;; Get match history
(define-read-only (get-match-history (student-a principal) (student-b principal))
  (map-get? match-history { student-a: student-a, student-b: student-b })
)

;; Get total registered students
(define-read-only (get-total-students)
  (var-get total-students)
)

;; Check if student is registered
(define-read-only (is-student-registered (student principal))
  (is-some (map-get? student-profiles student))
)

;; Check if student is active
(define-read-only (is-student-active (student principal))
  (match (map-get? student-profiles student)
    profile (get is-active profile)
    false
  )
)

;; Get student's average rating
(define-read-only (get-average-rating (student principal))
  (match (map-get? student-profiles student)
    profile (get average-rating profile)
    u0
  )
)
