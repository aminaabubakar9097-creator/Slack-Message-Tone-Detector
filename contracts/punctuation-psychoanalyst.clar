;; Punctuation Psychoanalyst Contract
;; Interprets periods vs no punctuation as emotional indicators
;; Analyzes punctuation patterns in messages to determine emotional context

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-MESSAGE (err u101))
(define-constant ERR-MESSAGE-TOO-SHORT (err u102))
(define-constant ERR-USER-NOT-FOUND (err u103))
(define-constant ERR-ANALYSIS-FAILED (err u104))

;; Tone level constants
(define-constant TONE-NEUTRAL u50)
(define-constant TONE-FRIENDLY u75)
(define-constant TONE-FORMAL u25)
(define-constant TONE-AGGRESSIVE u10)

;; Data Variables
(define-data-var total-analyses uint u0)
(define-data-var contract-active bool true)

;; Data Maps
;; Stores punctuation analysis results for messages
(define-map message-analysis
  { message-id: uint }
  {
    sender: principal,
    period-count: uint,
    exclamation-count: uint,
    question-count: uint,
    comma-count: uint,
    message-length: uint,
    tone-score: uint,
    is-aggressive: bool,
    timestamp: uint
  }
)

;; Stores user baseline punctuation patterns
(define-map user-baseline
  { user: principal }
  {
    total-messages: uint,
    avg-period-ratio: uint,
    avg-exclamation-ratio: uint,
    avg-question-ratio: uint,
    typical-tone-score: uint,
    last-updated: uint
  }
)

;; Stores detailed tone indicators
(define-map tone-indicators
  { message-id: uint }
  {
    has-multiple-periods: bool,
    has-no-punctuation: bool,
    has-excessive-exclamation: bool,
    period-density: uint,
    emotional-intensity: uint
  }
)

;; Read-only functions

;; Get analysis result for a specific message
(define-read-only (get-message-analysis (message-id uint))
  (map-get? message-analysis { message-id: message-id })
)

;; Get user's baseline punctuation pattern
(define-read-only (get-user-baseline (user principal))
  (map-get? user-baseline { user: user })
)

;; Get tone indicators for a message
(define-read-only (get-tone-indicators (message-id uint))
  (map-get? tone-indicators { message-id: message-id })
)

;; Get total number of analyses performed
(define-read-only (get-total-analyses)
  (ok (var-get total-analyses))
)

;; Check if contract is active
(define-read-only (is-contract-active)
  (ok (var-get contract-active))
)

;; Calculate tone score based on punctuation patterns
(define-read-only (calculate-tone-score 
  (period-count uint) 
  (exclamation-count uint) 
  (message-length uint))
  (let
    (
      (period-ratio (if (> message-length u0) 
        (/ (* period-count u100) message-length) 
        u0))
      (exclamation-ratio (if (> message-length u0) 
        (/ (* exclamation-count u100) message-length) 
        u0))
      (base-score TONE-NEUTRAL)
    )
    (ok 
      (if (is-eq period-count u0)
        ;; No periods = friendly/casual tone
        (+ base-score u20)
        (if (> period-ratio u15)
          ;; High period density = formal/aggressive
          (- base-score u20)
          ;; Normal period usage
          base-score
        )
      )
    )
  )
)

;; Public functions

;; Analyze punctuation in a message
(define-public (analyze-punctuation 
  (message-id uint)
  (period-count uint)
  (exclamation-count uint)
  (question-count uint)
  (comma-count uint)
  (message-length uint))
  (let
    (
      (sender tx-sender)
      (tone-score-result (unwrap! (calculate-tone-score period-count exclamation-count message-length) ERR-ANALYSIS-FAILED))
      (is-aggressive (< tone-score-result u30))
      (period-density (if (> message-length u0) (/ (* period-count u100) message-length) u0))
      (has-multiple-periods (> period-count u2))
      (has-no-punctuation (and (is-eq period-count u0) (is-eq exclamation-count u0) (is-eq question-count u0)))
      (has-excessive-exclamation (> exclamation-count u2))
      (emotional-intensity (+ exclamation-count question-count))
    )
    ;; Validate message length
    (asserts! (>= message-length u1) ERR-MESSAGE-TOO-SHORT)
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    
    ;; Store analysis result
    (map-set message-analysis
      { message-id: message-id }
      {
        sender: sender,
        period-count: period-count,
        exclamation-count: exclamation-count,
        question-count: question-count,
        comma-count: comma-count,
        message-length: message-length,
        tone-score: tone-score-result,
        is-aggressive: is-aggressive,
        timestamp: stacks-block-height
      }
    )
    
    ;; Store tone indicators
    (map-set tone-indicators
      { message-id: message-id }
      {
        has-multiple-periods: has-multiple-periods,
        has-no-punctuation: has-no-punctuation,
        has-excessive-exclamation: has-excessive-exclamation,
        period-density: period-density,
        emotional-intensity: emotional-intensity
      }
    )
    
    ;; Update total analyses counter
    (var-set total-analyses (+ (var-get total-analyses) u1))
    
    ;; Update user baseline
    (try! (update-user-baseline sender period-count exclamation-count question-count message-length tone-score-result))
    
    (ok { 
      message-id: message-id, 
      tone-score: tone-score-result, 
      is-aggressive: is-aggressive 
    })
  )
)

;; Update user's baseline punctuation pattern
(define-public (update-user-baseline
  (user principal)
  (period-count uint)
  (exclamation-count uint)
  (question-count uint)
  (message-length uint)
  (tone-score uint))
  (begin
    (asserts! (> message-length u0) ERR-MESSAGE-TOO-SHORT)
    (let
      (
        (existing-baseline (get-user-baseline user))
        (current-total (default-to u0 (get total-messages existing-baseline)))
        (new-total (+ current-total u1))
        (period-ratio (if (> message-length u0) (/ (* period-count u100) message-length) u0))
        (exclamation-ratio (if (> message-length u0) (/ (* exclamation-count u100) message-length) u0))
        (question-ratio (if (> message-length u0) (/ (* question-count u100) message-length) u0))
      )
      (map-set user-baseline
        { user: user }
        {
          total-messages: new-total,
          avg-period-ratio: (/ (+ (* (default-to u0 (get avg-period-ratio existing-baseline)) current-total) period-ratio) new-total),
          avg-exclamation-ratio: (/ (+ (* (default-to u0 (get avg-exclamation-ratio existing-baseline)) current-total) exclamation-ratio) new-total),
          avg-question-ratio: (/ (+ (* (default-to u0 (get avg-question-ratio existing-baseline)) current-total) question-ratio) new-total),
          typical-tone-score: (/ (+ (* (default-to TONE-NEUTRAL (get typical-tone-score existing-baseline)) current-total) tone-score) new-total),
          last-updated: stacks-block-height
        }
      )
      (ok true)
    )
  )
)

;; Toggle contract active status (owner only)
(define-public (set-contract-status (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-active active)
    (ok active)
  )
)

;; title: punctuation-psychoanalyst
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

