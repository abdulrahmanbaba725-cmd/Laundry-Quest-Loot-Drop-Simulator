;; Sock Pairing RNG Contract
;; Procedurally generates rare matching events for sock pairing

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-SOCK (err u101))
(define-constant ERR-ALREADY-PAIRED (err u102))
(define-constant ERR-INSUFFICIENT-SOCKS (err u103))
(define-constant ERR-INVALID-RARITY (err u104))

;; Rarity tiers
(define-constant RARITY-COMMON u1)
(define-constant RARITY-UNCOMMON u2)
(define-constant RARITY-RARE u3)
(define-constant RARITY-LEGENDARY u4)

;; XP rewards per rarity
(define-constant XP-COMMON u10)
(define-constant XP-UNCOMMON u25)
(define-constant XP-RARE u50)
(define-constant XP-LEGENDARY u150)

;; Probability thresholds (out of 100)
(define-constant THRESHOLD-LEGENDARY u97)
(define-constant THRESHOLD-RARE u85)
(define-constant THRESHOLD-UNCOMMON u60)

;; Data variables
(define-data-var total-pairings uint u0)
(define-data-var total-legendary-drops uint u0)
(define-data-var pairing-nonce uint u0)

;; Data maps
(define-map player-stats
  principal
  {
    total-pairings: uint,
    successful-matches: uint,
    common-matches: uint,
    uncommon-matches: uint,
    rare-matches: uint,
    legendary-matches: uint,
    total-xp-earned: uint,
    last-pairing-block: uint
  }
)

(define-map sock-inventory
  { owner: principal, sock-id: uint }
  {
    color: (string-ascii 20),
    pattern: (string-ascii 20),
    is-paired: bool,
    paired-with: (optional uint),
    rarity-tier: uint
  }
)

(define-map pairing-history
  uint
  {
    player: principal,
    sock1-id: uint,
    sock2-id: uint,
    rarity-achieved: uint,
    xp-earned: uint,
    block-height: uint,
    is-legendary: bool
  }
)

(define-map player-sock-count
  principal
  uint
)

;; Private functions

;; Generate pseudo-random number based on block height and nonce
(define-private (generate-random-number (max-value uint))
  (let
    (
      (nonce (var-get pairing-nonce))
      (random-seed (+ (* nonce u7919) (* stacks-block-height u2654435761)))
    )
    (var-set pairing-nonce (+ nonce u1))
    (mod random-seed max-value)
  )
)

;; Calculate rarity based on random number
(define-private (calculate-rarity (random-value uint))
  (if (>= random-value THRESHOLD-LEGENDARY)
    RARITY-LEGENDARY
    (if (>= random-value THRESHOLD-RARE)
      RARITY-RARE
      (if (>= random-value THRESHOLD-UNCOMMON)
        RARITY-UNCOMMON
        RARITY-COMMON
      )
    )
  )
)

;; Get XP reward based on rarity
(define-private (get-xp-for-rarity (rarity uint))
  (if (is-eq rarity RARITY-LEGENDARY)
    XP-LEGENDARY
    (if (is-eq rarity RARITY-RARE)
      XP-RARE
      (if (is-eq rarity RARITY-UNCOMMON)
        XP-UNCOMMON
        XP-COMMON
      )
    )
  )
)

;; Initialize player stats if not exists
(define-private (init-player-stats (player principal))
  (if (is-none (map-get? player-stats player))
    (map-set player-stats player
      {
        total-pairings: u0,
        successful-matches: u0,
        common-matches: u0,
        uncommon-matches: u0,
        rare-matches: u0,
        legendary-matches: u0,
        total-xp-earned: u0,
        last-pairing-block: u0
      }
    )
    true
  )
)

;; Public functions

;; Add a sock to player's inventory
(define-public (add-sock (sock-id uint) (color (string-ascii 20)) (pattern (string-ascii 20)))
  (let
    (
      (current-count (default-to u0 (map-get? player-sock-count tx-sender)))
    )
    (map-set sock-inventory
      { owner: tx-sender, sock-id: sock-id }
      {
        color: color,
        pattern: pattern,
        is-paired: false,
        paired-with: none,
        rarity-tier: RARITY-COMMON
      }
    )
    (map-set player-sock-count tx-sender (+ current-count u1))
    (ok sock-id)
  )
)

;; Attempt to pair two socks with RNG
(define-public (pair-socks (sock1-id uint) (sock2-id uint))
  (let
    (
      (player tx-sender)
      (sock1 (unwrap! (map-get? sock-inventory { owner: player, sock-id: sock1-id }) ERR-INVALID-SOCK))
      (sock2 (unwrap! (map-get? sock-inventory { owner: player, sock-id: sock2-id }) ERR-INVALID-SOCK))
      (random-val (generate-random-number u100))
      (rarity (calculate-rarity random-val))
      (xp-earned (get-xp-for-rarity rarity))
      (is-legendary (is-eq rarity RARITY-LEGENDARY))
      (pairing-id (var-get total-pairings))
    )
    ;; Check if socks are already paired
    (asserts! (not (get is-paired sock1)) ERR-ALREADY-PAIRED)
    (asserts! (not (get is-paired sock2)) ERR-ALREADY-PAIRED)
    
    ;; Initialize player stats
    (init-player-stats player)
    
    ;; Update sock pairing status
    (map-set sock-inventory
      { owner: player, sock-id: sock1-id }
      (merge sock1 {
        is-paired: true,
        paired-with: (some sock2-id),
        rarity-tier: rarity
      })
    )
    (map-set sock-inventory
      { owner: player, sock-id: sock2-id }
      (merge sock2 {
        is-paired: true,
        paired-with: (some sock1-id),
        rarity-tier: rarity
      })
    )
    
    ;; Record pairing history
    (map-set pairing-history pairing-id
      {
        player: player,
        sock1-id: sock1-id,
        sock2-id: sock2-id,
        rarity-achieved: rarity,
        xp-earned: xp-earned,
        block-height: stacks-block-height,
        is-legendary: is-legendary
      }
    )
    
    ;; Update player stats
    (let
      (
        (stats (unwrap! (map-get? player-stats player) ERR-NOT-AUTHORIZED))
      )
      (map-set player-stats player
        (merge stats {
          total-pairings: (+ (get total-pairings stats) u1),
          successful-matches: (+ (get successful-matches stats) u1),
          common-matches: (if (is-eq rarity RARITY-COMMON) (+ (get common-matches stats) u1) (get common-matches stats)),
          uncommon-matches: (if (is-eq rarity RARITY-UNCOMMON) (+ (get uncommon-matches stats) u1) (get uncommon-matches stats)),
          rare-matches: (if (is-eq rarity RARITY-RARE) (+ (get rare-matches stats) u1) (get rare-matches stats)),
          legendary-matches: (if (is-eq rarity RARITY-LEGENDARY) (+ (get legendary-matches stats) u1) (get legendary-matches stats)),
          total-xp-earned: (+ (get total-xp-earned stats) xp-earned),
          last-pairing-block: stacks-block-height
        })
      )
    )
    
    ;; Update global counters
    (var-set total-pairings (+ pairing-id u1))
    (if is-legendary
      (var-set total-legendary-drops (+ (var-get total-legendary-drops) u1))
      true
    )
    
    (ok { pairing-id: pairing-id, rarity: rarity, xp-earned: xp-earned })
  )
)

;; Read-only functions

;; Get player statistics
(define-read-only (get-player-stats (player principal))
  (map-get? player-stats player)
)

;; Get sock details
(define-read-only (get-sock-info (owner principal) (sock-id uint))
  (map-get? sock-inventory { owner: owner, sock-id: sock-id })
)

;; Get pairing history by ID
(define-read-only (get-pairing-details (pairing-id uint))
  (map-get? pairing-history pairing-id)
)

;; Get total pairings
(define-read-only (get-total-pairings)
  (ok (var-get total-pairings))
)

;; Get total legendary drops
(define-read-only (get-legendary-drop-count)
  (ok (var-get total-legendary-drops))
)

;; Get player sock count
(define-read-only (get-player-sock-count (player principal))
  (ok (default-to u0 (map-get? player-sock-count player)))
)

;; Calculate player success rate
(define-read-only (get-player-success-rate (player principal))
  (match (map-get? player-stats player)
    stats
      (let
        (
          (total (get total-pairings stats))
          (successful (get successful-matches stats))
        )
        (if (> total u0)
          (ok (/ (* successful u100) total))
          (ok u0)
        )
      )
    (ok u0)
  )
)

;; title: sock-pairing-rng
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

