;; Emoji Sentiment Oracle Contract
;; Determines if emoji is genuine approval or passive aggression
;; Analyzes emoji context and usage patterns to detect true sentiment

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-EMOJI (err u201))
(define-constant ERR-ANALYSIS-NOT-FOUND (err u202))
(define-constant ERR-INVALID-CONTEXT (err u203))
(define-constant ERR-SENTIMENT-FAILED (err u204))

;; Sentiment level constants
(define-constant SENTIMENT-GENUINE u80)
(define-constant SENTIMENT-NEUTRAL u50)
(define-constant SENTIMENT-PASSIVE-AGGRESSIVE u20)
(define-constant SENTIMENT-NEGATIVE u10)

;; Emoji type constants
(define-constant EMOJI-THUMBS-UP u1)
(define-constant EMOJI-SMILE u2)
(define-constant EMOJI-FIRE u3)
(define-constant EMOJI-EYES u4)
(define-constant EMOJI-OK-HAND u5)

;; Data Variables
(define-data-var total-emoji-analyses uint u0)
(define-data-var passive-aggressive-detected uint u0)
(define-data-var contract-enabled bool true)

;; Data Maps
;; Stores emoji sentiment analysis results
(define-map emoji-analysis
  { analysis-id: uint }
  {
    analyzer: principal,
    emoji-type: uint,
    context-length: uint,
    response-time: uint,
    is-standalone: bool,
    sentiment-score: uint,
    is-passive-aggressive: bool,
    confidence-level: uint,
    timestamp: uint
  }
)

;; Stores user emoji usage patterns
(define-map user-emoji-pattern
  { user: principal }
  {
    total-emojis-sent: uint,
    thumbs-up-count: uint,
    passive-aggressive-frequency: uint,
    genuine-frequency: uint,
    avg-sentiment-score: uint,
    last-analysis: uint
  }
)

;; Stores emoji context indicators
(define-map context-indicators
  { analysis-id: uint }
  {
    has-preceding-text: bool,
    has-following-text: bool,
    is-immediate-response: bool,
    context-score: uint,
    aggression-markers: uint
  }
)

;; Stores emoji sentiment database
(define-map emoji-sentiment-db
  { emoji-type: uint }
  {
    base-sentiment: uint,
    passive-aggressive-probability: uint,
    context-sensitivity: uint,
    total-occurrences: uint
  }
)

;; Read-only functions

;; Get emoji analysis result
(define-read-only (get-emoji-analysis (analysis-id uint))
  (map-get? emoji-analysis { analysis-id: analysis-id })
)

;; Get user's emoji usage pattern
(define-read-only (get-user-pattern (user principal))
  (map-get? user-emoji-pattern { user: user })
)

;; Get context indicators for analysis
(define-read-only (get-context-indicators (analysis-id uint))
  (map-get? context-indicators { analysis-id: analysis-id })
)

;; Get emoji sentiment data from database
(define-read-only (get-emoji-sentiment-data (emoji-type uint))
  (map-get? emoji-sentiment-db { emoji-type: emoji-type })
)

;; Get total emoji analyses performed
(define-read-only (get-total-analyses)
  (ok (var-get total-emoji-analyses))
)

;; Get passive aggressive detection count
(define-read-only (get-passive-aggressive-count)
  (ok (var-get passive-aggressive-detected))
)

;; Check if contract is enabled
(define-read-only (is-contract-enabled)
  (ok (var-get contract-enabled))
)

;; Calculate sentiment score based on context
(define-read-only (calculate-sentiment-score
  (emoji-type uint)
  (is-standalone bool)
  (response-time uint)
  (context-length uint))
  (let
    (
      (base-sentiment (default-to SENTIMENT-NEUTRAL 
        (get base-sentiment (map-get? emoji-sentiment-db { emoji-type: emoji-type }))))
      (standalone-penalty (if is-standalone u15 u0))
      (quick-response-bonus (if (< response-time u10) u10 u0))
      (context-bonus (if (> context-length u20) u5 u0))
    )
    (ok 
      (if (> (+ standalone-penalty) (+ quick-response-bonus context-bonus))
        (if (>= base-sentiment standalone-penalty)
          (- base-sentiment standalone-penalty)
          u0)
        (+ base-sentiment quick-response-bonus context-bonus)
      )
    )
  )
)

;; Public functions

;; Analyze emoji sentiment in context
(define-public (analyze-emoji
  (analysis-id uint)
  (emoji-type uint)
  (context-length uint)
  (response-time uint)
  (is-standalone bool)
  (has-preceding-text bool)
  (has-following-text bool))
  (let
    (
      (analyzer tx-sender)
      (sentiment-score-result (unwrap! (calculate-sentiment-score emoji-type is-standalone response-time context-length) ERR-SENTIMENT-FAILED))
      (is-immediate-response (< response-time u5))
      (aggression-markers (if (and is-standalone (not has-preceding-text)) u1 u0))
      (context-score (+ (if has-preceding-text u25 u0) (if has-following-text u25 u0)))
      (is-passive-aggressive (< sentiment-score-result SENTIMENT-PASSIVE-AGGRESSIVE))
      (confidence-level (if (> context-length u50) u90 u60))
    )
    ;; Validate inputs
    (asserts! (var-get contract-enabled) ERR-NOT-AUTHORIZED)
    (asserts! (> emoji-type u0) ERR-INVALID-EMOJI)
    (asserts! (>= context-length u0) ERR-INVALID-CONTEXT)
    
    ;; Store analysis result
    (map-set emoji-analysis
      { analysis-id: analysis-id }
      {
        analyzer: analyzer,
        emoji-type: emoji-type,
        context-length: context-length,
        response-time: response-time,
        is-standalone: is-standalone,
        sentiment-score: sentiment-score-result,
        is-passive-aggressive: is-passive-aggressive,
        confidence-level: confidence-level,
        timestamp: stacks-block-height
      }
    )
    
    ;; Store context indicators
    (map-set context-indicators
      { analysis-id: analysis-id }
      {
        has-preceding-text: has-preceding-text,
        has-following-text: has-following-text,
        is-immediate-response: is-immediate-response,
        context-score: context-score,
        aggression-markers: aggression-markers
      }
    )
    
    ;; Update counters
    (var-set total-emoji-analyses (+ (var-get total-emoji-analyses) u1))
    (if is-passive-aggressive
      (var-set passive-aggressive-detected (+ (var-get passive-aggressive-detected) u1))
      true
    )
    
    ;; Update user pattern
    (try! (record-emoji-pattern analyzer emoji-type sentiment-score-result is-passive-aggressive))
    
    ;; Update emoji database
    (try! (update-emoji-database emoji-type sentiment-score-result))
    
    (ok {
      analysis-id: analysis-id,
      sentiment-score: sentiment-score-result,
      is-passive-aggressive: is-passive-aggressive,
      confidence: confidence-level
    })
  )
)

;; Record user emoji usage pattern
(define-public (record-emoji-pattern
  (user principal)
  (emoji-type uint)
  (sentiment-score uint)
  (is-passive-aggressive bool))
  (begin
    (asserts! (> emoji-type u0) ERR-INVALID-EMOJI)
    (let
      (
        (existing-pattern (get-user-pattern user))
        (current-total (default-to u0 (get total-emojis-sent existing-pattern)))
        (new-total (+ current-total u1))
        (thumbs-up-increment (if (is-eq emoji-type EMOJI-THUMBS-UP) u1 u0))
        (passive-aggressive-increment (if is-passive-aggressive u1 u0))
        (genuine-increment (if (>= sentiment-score SENTIMENT-GENUINE) u1 u0))
      )
      (map-set user-emoji-pattern
        { user: user }
        {
          total-emojis-sent: new-total,
          thumbs-up-count: (+ (default-to u0 (get thumbs-up-count existing-pattern)) thumbs-up-increment),
          passive-aggressive-frequency: (+ (default-to u0 (get passive-aggressive-frequency existing-pattern)) passive-aggressive-increment),
          genuine-frequency: (+ (default-to u0 (get genuine-frequency existing-pattern)) genuine-increment),
          avg-sentiment-score: (/ (+ (* (default-to SENTIMENT-NEUTRAL (get avg-sentiment-score existing-pattern)) current-total) sentiment-score) new-total),
          last-analysis: stacks-block-height
        }
      )
      (ok true)
    )
  )
)

;; Update emoji sentiment database
(define-public (update-emoji-database
  (emoji-type uint)
  (sentiment-score uint))
  (begin
    (asserts! (> emoji-type u0) ERR-INVALID-EMOJI)
    (let
      (
        (existing-data (get-emoji-sentiment-data emoji-type))
        (current-occurrences (default-to u0 (get total-occurrences existing-data)))
        (new-occurrences (+ current-occurrences u1))
        (is-passive-aggressive (< sentiment-score SENTIMENT-PASSIVE-AGGRESSIVE))
        (passive-aggressive-prob (default-to u0 (get passive-aggressive-probability existing-data)))
        (new-passive-aggressive-prob (if is-passive-aggressive 
          (+ passive-aggressive-prob u1) 
          passive-aggressive-prob))
      )
      (map-set emoji-sentiment-db
        { emoji-type: emoji-type }
        {
          base-sentiment: (/ (+ (* (default-to SENTIMENT-NEUTRAL (get base-sentiment existing-data)) current-occurrences) sentiment-score) new-occurrences),
          passive-aggressive-probability: (/ (* new-passive-aggressive-prob u100) new-occurrences),
          context-sensitivity: (default-to u50 (get context-sensitivity existing-data)),
          total-occurrences: new-occurrences
        }
      )
      (ok true)
    )
  )
)

;; Initialize emoji sentiment data (owner only)
(define-public (initialize-emoji-data
  (emoji-type uint)
  (base-sentiment uint)
  (context-sensitivity uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set emoji-sentiment-db
      { emoji-type: emoji-type }
      {
        base-sentiment: base-sentiment,
        passive-aggressive-probability: u0,
        context-sensitivity: context-sensitivity,
        total-occurrences: u0
      }
    )
    (ok true)
  )
)

;; Toggle contract enabled status (owner only)
(define-public (set-contract-status (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-enabled enabled)
    (ok enabled)
  )
)

;; title: emoji-sentiment-oracle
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

