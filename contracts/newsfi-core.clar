;; NewsFi - Blockchain Journalism Platform
;; A decentralized platform rewarding verified reporting through community validation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-already-voted (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-insufficient-stake (err u107))
(define-constant err-transfer-failed (err u108))
(define-constant err-invalid-parameters (err u109))
(define-constant err-already-verified (err u110))
(define-constant err-already-rejected (err u111))

;; Article status constants
(define-constant status-pending u0)
(define-constant status-verified u1)
(define-constant status-rejected u2)

;; Platform parameters
(define-data-var minimum-stake uint u100000000) ;; 100 STX in microSTX
(define-data-var verification-threshold uint u10)
(define-data-var rejection-threshold uint u5)
(define-data-var platform-fee-percentage uint u5) ;; 5%
(define-data-var verifier-reward-percentage uint u10) ;; 10% of stake
(define-data-var article-counter uint u0)

;; Data structures
(define-map articles
  uint
  {
    journalist: principal,
    content-hash: (buff 32),
    title: (string-ascii 256),
    category: (string-ascii 64),
    submission-height: uint,
    status: uint,
    staked-amount: uint,
    positive-votes: uint,
    negative-votes: uint,
    total-tips: uint,
    verifier-count: uint
  }
)

(define-map journalist-profiles
  principal
  {
    total-articles: uint,
    verified-articles: uint,
    total-earnings: uint,
    reputation-score: uint,
    joined-height: uint
  }
)

(define-map article-votes
  { article-id: uint, voter: principal }
  { vote-type: bool, vote-height: uint }
)

(define-map verifiers-rewarded
  { article-id: uint, verifier: principal }
  { rewarded: bool, amount: uint }
)

;; Read-only functions

(define-read-only (get-article (article-id uint))
  (map-get? articles article-id)
)

(define-read-only (get-journalist-profile (journalist principal))
  (map-get? journalist-profiles journalist)
)

(define-read-only (has-voted (article-id uint) (voter principal))
  (is-some (map-get? article-votes { article-id: article-id, voter: voter }))
)

(define-read-only (get-vote-details (article-id uint) (voter principal))
  (map-get? article-votes { article-id: article-id, voter: voter })
)

(define-read-only (get-minimum-stake)
  (var-get minimum-stake)
)

(define-read-only (get-verification-threshold)
  (var-get verification-threshold)
)

(define-read-only (get-rejection-threshold)
  (var-get rejection-threshold)
)

(define-read-only (get-platform-fee-percentage)
  (var-get platform-fee-percentage)
)

(define-read-only (get-article-counter)
  (var-get article-counter)
)

(define-read-only (calculate-reputation-score (journalist principal))
  (match (map-get? journalist-profiles journalist)
    profile
      (if (> (get total-articles profile) u0)
        (/ (* (get verified-articles profile) u100) (get total-articles profile))
        u0
      )
    u0
  )
)

(define-read-only (is-article-verified (article-id uint))
  (match (map-get? articles article-id)
    article (is-eq (get status article) status-verified)
    false
  )
)

(define-read-only (is-article-rejected (article-id uint))
  (match (map-get? articles article-id)
    article (is-eq (get status article) status-rejected)
    false
  )
)

(define-read-only (get-verifier-reward (article-id uint) (verifier principal))
  (map-get? verifiers-rewarded { article-id: article-id, verifier: verifier })
)

;; Private functions

(define-private (initialize-journalist-profile (journalist principal))
  (if (is-none (map-get? journalist-profiles journalist))
    (map-set journalist-profiles journalist {
      total-articles: u0,
      verified-articles: u0,
      total-earnings: u0,
      reputation-score: u0,
      joined-height: stacks-block-height
    })
    true
  )
)

(define-private (increment-journalist-articles (journalist principal))
  (match (map-get? journalist-profiles journalist)
    profile
      (map-set journalist-profiles journalist
        (merge profile { total-articles: (+ (get total-articles profile) u1) })
      )
    false
  )
)

(define-private (increment-verified-articles (journalist principal))
  (match (map-get? journalist-profiles journalist)
    profile
      (let
        (
          (new-verified (+ (get verified-articles profile) u1))
          (total (get total-articles profile))
          (new-reputation (if (> total u0) (/ (* new-verified u100) total) u0))
        )
        (map-set journalist-profiles journalist
          (merge profile {
            verified-articles: new-verified,
            reputation-score: new-reputation
          })
        )
      )
    false
  )
)

(define-private (add-journalist-earnings (journalist principal) (amount uint))
  (match (map-get? journalist-profiles journalist)
    profile
      (map-set journalist-profiles journalist
        (merge profile { total-earnings: (+ (get total-earnings profile) amount) })
      )
    false
  )
)

(define-private (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percentage)) u100)
)

(define-private (calculate-journalist-amount (amount uint))
  (- amount (calculate-platform-fee amount))
)

(define-private (calculate-verifier-reward-pool (staked-amount uint))
  (/ (* staked-amount (var-get verifier-reward-percentage)) u100)
)

(define-private (calculate-individual-verifier-reward (reward-pool uint) (verifier-count uint))
  (if (> verifier-count u0)
    (/ reward-pool verifier-count)
    u0
  )
)

;; Public functions

(define-public (submit-article
    (content-hash (buff 32))
    (title (string-ascii 256))
    (category (string-ascii 64))
    (stake-amount uint)
  )
  (let
    (
      (article-id (+ (var-get article-counter) u1))
      (journalist tx-sender)
    )
    (asserts! (>= stake-amount (var-get minimum-stake)) err-insufficient-stake)
    (asserts! (> (len title) u0) err-invalid-parameters)
    (asserts! (> (len category) u0) err-invalid-parameters)
    
    ;; Transfer stake from journalist to contract
    (match (stx-transfer? stake-amount tx-sender (as-contract tx-sender))
      success
        (begin
          ;; Initialize journalist profile if needed
          (initialize-journalist-profile journalist)
          
          ;; Create article
          (map-set articles article-id {
            journalist: journalist,
            content-hash: content-hash,
            title: title,
            category: category,
            submission-height: stacks-block-height,
            status: status-pending,
            staked-amount: stake-amount,
            positive-votes: u0,
            negative-votes: u0,
            total-tips: u0,
            verifier-count: u0
          })
          
          ;; Update counters
          (var-set article-counter article-id)
          (increment-journalist-articles journalist)
          
          (ok article-id)
        )
      error err-transfer-failed
    )
  )
)

(define-public (vote-on-article (article-id uint) (positive bool))
  (let
    (
      (voter tx-sender)
      (article-data (unwrap! (map-get? articles article-id) err-not-found))
    )
    ;; Validations
    (asserts! (is-eq (get status article-data) status-pending) err-invalid-status)
    (asserts! (not (has-voted article-id voter)) err-already-voted)
    (asserts! (not (is-eq voter (get journalist article-data))) err-unauthorized)
    
    ;; Record vote
    (map-set article-votes
      { article-id: article-id, voter: voter }
      { vote-type: positive, vote-height: stacks-block-height }
    )
    
    ;; Update article vote counts
    (if positive
      (map-set articles article-id
        (merge article-data {
          positive-votes: (+ (get positive-votes article-data) u1),
          verifier-count: (+ (get verifier-count article-data) u1)
        })
      )
      (map-set articles article-id
        (merge article-data {
          negative-votes: (+ (get negative-votes article-data) u1)
        })
      )
    )
    
    (ok true)
  )
)

(define-public (finalize-verification (article-id uint))
  (let
    (
      (article-data (unwrap! (map-get? articles article-id) err-not-found))
      (journalist (get journalist article-data))
      (staked-amount (get staked-amount article-data))
      (positive-votes (get positive-votes article-data))
      (negative-votes (get negative-votes article-data))
    )
    ;; Validations
    (asserts! (is-eq (get status article-data) status-pending) err-invalid-status)
    (asserts! (>= positive-votes (var-get verification-threshold)) err-invalid-parameters)
    
    ;; Mark as verified
    (map-set articles article-id
      (merge article-data { status: status-verified })
    )
    
    ;; Update journalist profile
    (increment-verified-articles journalist)
    
    ;; Return stake to journalist
    (match (as-contract (stx-transfer? staked-amount tx-sender journalist))
      success
        (begin
          (add-journalist-earnings journalist staked-amount)
          (ok true)
        )
      error err-transfer-failed
    )
  )
)

(define-public (reject-article (article-id uint))
  (let
    (
      (article-data (unwrap! (map-get? articles article-id) err-not-found))
      (negative-votes (get negative-votes article-data))
    )
    ;; Validations
    (asserts! (is-eq (get status article-data) status-pending) err-invalid-status)
    (asserts! (>= negative-votes (var-get rejection-threshold)) err-invalid-parameters)
    
    ;; Mark as rejected (stake is kept by contract)
    (map-set articles article-id
      (merge article-data { status: status-rejected })
    )
    
    (ok true)
  )
)

(define-public (claim-verifier-reward (article-id uint))
  (let
    (
      (verifier tx-sender)
      (article-data (unwrap! (map-get? articles article-id) err-not-found))
      (vote-data (unwrap! (get-vote-details article-id verifier) err-unauthorized))
      (already-claimed (get-verifier-reward article-id verifier))
    )
    ;; Validations
    (asserts! (is-eq (get status article-data) status-verified) err-invalid-status)
    (asserts! (get vote-type vote-data) err-unauthorized) ;; Must have voted positive
    (asserts! (is-none already-claimed) err-already-exists)
    
    ;; Calculate reward
    (let
      (
        (reward-pool (calculate-verifier-reward-pool (get staked-amount article-data)))
        (reward (calculate-individual-verifier-reward reward-pool (get verifier-count article-data)))
      )
      (asserts! (> reward u0) err-invalid-amount)
      
      ;; Mark as rewarded
      (map-set verifiers-rewarded
        { article-id: article-id, verifier: verifier }
        { rewarded: true, amount: reward }
      )
      
      ;; Transfer reward
      (match (as-contract (stx-transfer? reward tx-sender verifier))
        success (ok reward)
        error err-transfer-failed
      )
    )
  )
)

(define-public (tip-article (article-id uint) (tip-amount uint))
  (let
    (
      (article-data (unwrap! (map-get? articles article-id) err-not-found))
      (journalist (get journalist article-data))
      (platform-fee (calculate-platform-fee tip-amount))
      (journalist-amount (calculate-journalist-amount tip-amount))
    )
    ;; Validations
    (asserts! (is-eq (get status article-data) status-verified) err-invalid-status)
    (asserts! (> tip-amount u0) err-invalid-amount)
    
    ;; Transfer tip to contract first
    (match (stx-transfer? tip-amount tx-sender (as-contract tx-sender))
      success
        (begin
          ;; Update article tips
          (map-set articles article-id
            (merge article-data {
              total-tips: (+ (get total-tips article-data) tip-amount)
            })
          )
          
          ;; Transfer journalist portion
          (match (as-contract (stx-transfer? journalist-amount tx-sender journalist))
            success-transfer
              (begin
                (add-journalist-earnings journalist journalist-amount)
                (ok true)
              )
            error err-transfer-failed
          )
        )
      error err-transfer-failed
    )
  )
)

;; Administrative functions

(define-public (set-minimum-stake (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-minimum u0) err-invalid-parameters)
    (var-set minimum-stake new-minimum)
    (ok true)
  )
)

(define-public (set-verification-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-threshold u0) err-invalid-parameters)
    (var-set verification-threshold new-threshold)
    (ok true)
  )
)

(define-public (set-rejection-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-threshold u0) err-invalid-parameters)
    (var-set rejection-threshold new-threshold)
    (ok true)
  )
)

(define-public (set-platform-fee-percentage (new-percentage uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-percentage u100) err-invalid-parameters)
    (var-set platform-fee-percentage new-percentage)
    (ok true)
  )
)

(define-public (set-verifier-reward-percentage (new-percentage uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-percentage u100) err-invalid-parameters)
    (var-set verifier-reward-percentage new-percentage)
    (ok true)
  )
)

(define-public (withdraw-platform-fees (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (match (as-contract (stx-transfer? amount tx-sender recipient))
      success (ok true)
      error err-transfer-failed
    )
  )
)

;; title: newsfi-core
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

