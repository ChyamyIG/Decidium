;; Decidium - Community-Owned DAO Governance Protocol on Stacks
;; A smart contract for decentralized governance with proposal voting and treasury management

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant PROPOSAL-DURATION u1008) ;; ~7 days in blocks
(define-constant MIN-VOTING-POWER u1000000) ;; Minimum tokens to create proposal
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PROPOSAL (err u101))
(define-constant ERR-PROPOSAL-EXPIRED (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))
(define-constant ERR-INVALID-ACTION (err u105))

;; Data Maps
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 256),
    description: (string-ascii 1024),
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    status: (string-ascii 16),
    action-type: (string-ascii 32),
    execution-data: (optional (buff 256))
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote-choice: (string-ascii 8), voting-power: uint }
)

(define-map member-stakes
  { member: principal }
  { stake-amount: uint, joined-block: uint }
)

(define-map governance-treasury
  { recipient: principal }
  { amount: uint }
)

;; Data Variables
(define-data-var proposal-counter uint u0)
(define-data-var total-staked uint u0)

;; Get next proposal ID
(define-private (get-next-proposal-id)
  (let ((current (var-get proposal-counter)))
    (var-set proposal-counter (+ current u1))
    current
  )
)

;; Create a new proposal
(define-public (create-proposal (title (string-ascii 256)) (description (string-ascii 1024)) (action-type (string-ascii 32)))
  (let (
    (proposer-stake (default-to u0 (get stake-amount (map-get? member-stakes { member: tx-sender }))))
    (proposal-id (get-next-proposal-id))
    (end-block (+ burn-block-height PROPOSAL-DURATION))
  )
    (asserts! (>= proposer-stake MIN-VOTING-POWER) ERR-INSUFFICIENT-BALANCE)
    (asserts! (or (is-eq action-type "transfer") (is-eq action-type "parameter-change") (is-eq action-type "upgrade")) ERR-INVALID-ACTION)
    (map-insert proposals
      { proposal-id: proposal-id }
      {
        proposer: tx-sender,
        title: title,
        description: description,
        votes-for: u0,
        votes-against: u0,
        start-block: burn-block-height,
        end-block: end-block,
        status: "active",
        action-type: action-type,
        execution-data: none
      }
    )
    (ok proposal-id)
  )
)

;; Stake tokens to gain voting power
(define-public (stake (amount uint))
  (let ((current-stake (default-to u0 (get stake-amount (map-get? member-stakes { member: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set member-stakes
      { member: tx-sender }
      { stake-amount: (+ current-stake amount), joined-block: burn-block-height }
    )
    (var-set total-staked (+ (var-get total-staked) amount))
    (ok true)
  )
)

;; Cast a vote on a proposal
(define-public (vote (proposal-id uint) (choice (string-ascii 8)))
  (let (
    (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-INVALID-PROPOSAL))
    (voter-stake (default-to u0 (get stake-amount (map-get? member-stakes { member: tx-sender }))))
    (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
  )
    (asserts! (is-eq (get status proposal) "active") ERR-PROPOSAL-EXPIRED)
    (asserts! (< burn-block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (> voter-stake u0) ERR-INSUFFICIENT-BALANCE)
    (asserts! (or (is-eq choice "for") (is-eq choice "against")) ERR-INVALID-PROPOSAL)
    
    (if (is-eq choice "for")
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) voter-stake) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) voter-stake) })
      )
    )
    
    (map-insert votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote-choice: choice, voting-power: voter-stake }
    )
    (ok true)
  )
)

;; Finalize a proposal after voting period ends
(define-public (finalize-proposal (proposal-id uint))
  (let ((proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-INVALID-PROPOSAL)))
    (asserts! (>= burn-block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
    (asserts! (is-eq (get status proposal) "active") ERR-INVALID-PROPOSAL)
    
    (if (> (get votes-for proposal) (get votes-against proposal))
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { status: "passed" })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { status: "failed" })
      )
    )
    (ok true)
  )
)

;; Withdraw staked tokens
(define-public (unstake (amount uint))
  (let ((member-stake (unwrap! (map-get? member-stakes { member: tx-sender }) ERR-INSUFFICIENT-BALANCE)))
    (asserts! (>= (get stake-amount member-stake) amount) ERR-INSUFFICIENT-BALANCE)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set member-stakes
      { member: tx-sender }
      { stake-amount: (- (get stake-amount member-stake) amount), joined-block: (get joined-block member-stake) }
    )
    (var-set total-staked (- (var-get total-staked) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-member-stake (member principal))
  (map-get? member-stakes { member: member })
)

(define-read-only (get-total-staked)
  (var-get total-staked)
)

(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)