;; CommunityHub - Decentralized Community Management Smart Contract
;; A platform for building and governing decentralized communities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var next-thread-id uint u1)
(define-data-var hub-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map community-members 
  { member-address: principal }
  {
    display-name: (string-ascii 50),
    member-description: (string-utf8 500),
    influence-score: uint,
    threads-count: uint,
    followers-count: uint,
    following-count: uint,
    joined-at: uint,
    is-verified: bool
  }
)

(define-map discussion-threads
  { thread-id: uint }
  {
    thread-creator: principal,
    discussion-content: (string-utf8 2000),
    upvotes-count: uint,
    shares-count: uint,
    created-at: uint,
    contributions-total: uint,
    is-pinned: bool
  }
)

(define-map member-relationships
  { follower: principal, following: principal }
  { followed-at: uint }
)

(define-map thread-upvotes
  { thread-id: uint, voter: principal }
  { voted-at: uint }
)

(define-map thread-contributions
  { thread-id: uint, contributor: principal }
  { contribution-amount: uint, contributed-at: uint }
)

(define-map member-statistics
  { member-address: principal }
  {
    total-contributions-received: uint,
    total-contributions-sent: uint,
    stx-balance-weight: uint,
    community-engagement-blocks: uint
  }
)

;; Helper Functions
(define-private (is-valid-display-name (display-name (string-ascii 50)))
  (and 
    (> (len display-name) u2)
    (< (len display-name) u51)
  )
)

(define-private (calculate-influence-score (member principal))
  (let (
    (member-data (unwrap! (map-get? community-members { member-address: member }) u0))
    (statistics (default-to 
      { total-contributions-received: u0, total-contributions-sent: u0, stx-balance-weight: u0, community-engagement-blocks: u0 }
      (map-get? member-statistics { member-address: member })
    ))
  )
  (+
    ;; Base score from threads and community activity
    (* (get threads-count member-data) u10)
    (* (get followers-count member-data) u5)
    ;; Contributions received add to influence
    (/ (get total-contributions-received statistics) u1000000)
    ;; STX balance contributes to influence
    (/ (get stx-balance-weight statistics) u10000000)
    ;; Community engagement bonus
    (/ (get community-engagement-blocks statistics) u1000)
  ))
)

;; Public Functions

;; Join CommunityHub
(define-public (join-community (display-name (string-ascii 50)) (member-description (string-utf8 500)))
  (let (
    (current-block burn-block-height)
  )
    (asserts! (is-valid-display-name display-name) err-invalid-input)
    (asserts! (is-none (map-get? community-members { member-address: tx-sender })) err-already-exists)
    
    (map-set community-members 
      { member-address: tx-sender }
      {
        display-name: display-name,
        member-description: member-description,
        influence-score: u0,
        threads-count: u0,
        followers-count: u0,
        following-count: u0,
        joined-at: current-block,
        is-verified: false
      }
    )
    
    (map-set member-statistics
      { member-address: tx-sender }
      {
        total-contributions-received: u0,
        total-contributions-sent: u0,
        stx-balance-weight: (stx-get-balance tx-sender),
        community-engagement-blocks: u0
      }
    )
    
    (ok true)
  )
)

;; Create a new discussion thread
(define-public (create-thread (discussion-content (string-utf8 2000)))
  (let (
    (thread-id (var-get next-thread-id))
    (current-block burn-block-height)
    (member-data (unwrap! (map-get? community-members { member-address: tx-sender }) err-not-found))
  )
    (asserts! (> (len discussion-content) u0) err-invalid-input)
    (asserts! (<= (len discussion-content) u2000) err-invalid-input)
    
    ;; Create the thread
    (map-set discussion-threads
      { thread-id: thread-id }
      {
        thread-creator: tx-sender,
        discussion-content: discussion-content,
        upvotes-count: u0,
        shares-count: u0,
        created-at: current-block,
        contributions-total: u0,
        is-pinned: false
      }
    )
    
    ;; Update member thread count
    (map-set community-members
      { member-address: tx-sender }
      (merge member-data { threads-count: (+ (get threads-count member-data) u1) })
    )
    
    ;; Increment thread ID counter
    (var-set next-thread-id (+ thread-id u1))
    
    ;; Update influence score
    (try! (update-influence-score tx-sender))
    
    (ok thread-id)
  )
)

;; Follow another member
(define-public (follow-member (member-to-follow principal))
  (let (
    (follower-data (unwrap! (map-get? community-members { member-address: tx-sender }) err-not-found))
    (following-data (unwrap! (map-get? community-members { member-address: member-to-follow }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (not (is-eq tx-sender member-to-follow)) err-invalid-input)
    (asserts! (is-none (map-get? member-relationships { follower: tx-sender, following: member-to-follow })) err-already-exists)
    
    ;; Create follow relationship
    (map-set member-relationships
      { follower: tx-sender, following: member-to-follow }
      { followed-at: current-block }
    )
    
    ;; Update follower's following count
    (map-set community-members
      { member-address: tx-sender }
      (merge follower-data { following-count: (+ (get following-count follower-data) u1) })
    )
    
    ;; Update followed member's followers count
    (map-set community-members
      { member-address: member-to-follow }
      (merge following-data { followers-count: (+ (get followers-count following-data) u1) })
    )
    
    ;; Update influence scores
    (try! (update-influence-score tx-sender))
    (try! (update-influence-score member-to-follow))
    
    (ok true)
  )
)

;; Upvote a thread
(define-public (upvote-thread (thread-id uint))
  (let (
    (thread-data (unwrap! (map-get? discussion-threads { thread-id: thread-id }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (is-some (map-get? community-members { member-address: tx-sender })) err-unauthorized)
    (asserts! (is-none (map-get? thread-upvotes { thread-id: thread-id, voter: tx-sender })) err-already-exists)
    
    ;; Create upvote record
    (map-set thread-upvotes
      { thread-id: thread-id, voter: tx-sender }
      { voted-at: current-block }
    )
    
    ;; Update thread upvote count
    (map-set discussion-threads
      { thread-id: thread-id }
      (merge thread-data { upvotes-count: (+ (get upvotes-count thread-data) u1) })
    )
    
    ;; Update creator's influence
    (try! (update-influence-score (get thread-creator thread-data)))
    
    (ok true)
  )
)

;; Send contributions to a thread creator
(define-public (contribute-to-thread (thread-id uint) (contribution-amount uint))
  (let (
    (thread-data (unwrap! (map-get? discussion-threads { thread-id: thread-id }) err-not-found))
    (thread-creator (get thread-creator thread-data))
    (current-block burn-block-height)
    (contributor-statistics (default-to 
      { total-contributions-received: u0, total-contributions-sent: u0, stx-balance-weight: u0, community-engagement-blocks: u0 }
      (map-get? member-statistics { member-address: tx-sender })
    ))
    (creator-statistics (default-to 
      { total-contributions-received: u0, total-contributions-sent: u0, stx-balance-weight: u0, community-engagement-blocks: u0 }
      (map-get? member-statistics { member-address: thread-creator })
    ))
  )
    (asserts! (> contribution-amount u0) err-invalid-input)
    (asserts! (not (is-eq tx-sender thread-creator)) err-invalid-input)
    
    ;; Transfer STX to thread creator
    (try! (stx-transfer? contribution-amount tx-sender thread-creator))
    
    ;; Record the contribution transfer
    (map-set thread-contributions
      { thread-id: thread-id, contributor: tx-sender }
      { contribution-amount: contribution-amount, contributed-at: current-block }
    )
    
    ;; Update thread contributions total
    (map-set discussion-threads
      { thread-id: thread-id }
      (merge thread-data { contributions-total: (+ (get contributions-total thread-data) contribution-amount) })
    )
    
    ;; Update contributor statistics
    (map-set member-statistics
      { member-address: tx-sender }
      (merge contributor-statistics { total-contributions-sent: (+ (get total-contributions-sent contributor-statistics) contribution-amount) })
    )
    
    ;; Update creator statistics
    (map-set member-statistics
      { member-address: thread-creator }
      (merge creator-statistics { total-contributions-received: (+ (get total-contributions-received creator-statistics) contribution-amount) })
    )
    
    ;; Update influence scores
    (try! (update-influence-score tx-sender))
    (try! (update-influence-score thread-creator))
    
    (ok true)
  )
)

;; Update member influence score
(define-private (update-influence-score (member principal))
  (let (
    (member-data (unwrap! (map-get? community-members { member-address: member }) (err u0)))
    (new-score (calculate-influence-score member))
  )
    (map-set community-members
      { member-address: member }
      (merge member-data { influence-score: new-score })
    )
    (ok new-score)
  )
)

;; Read-only functions

;; Get member profile
(define-read-only (get-member-profile (member principal))
  (map-get? community-members { member-address: member })
)

;; Get thread details
(define-read-only (get-thread (thread-id uint))
  (map-get? discussion-threads { thread-id: thread-id })
)

;; Check if member follows another member
(define-read-only (is-following (follower principal) (following principal))
  (is-some (map-get? member-relationships { follower: follower, following: following }))
)

;; Get member statistics
(define-read-only (get-member-statistics (member principal))
  (map-get? member-statistics { member-address: member })
)

;; Check if member upvoted a thread
(define-read-only (has-upvoted-thread (thread-id uint) (member principal))
  (is-some (map-get? thread-upvotes { thread-id: thread-id, voter: member }))
)

;; Get current thread ID counter
(define-read-only (get-next-thread-id)
  (var-get next-thread-id))