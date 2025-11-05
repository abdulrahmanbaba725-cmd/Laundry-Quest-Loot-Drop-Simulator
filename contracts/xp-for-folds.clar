;; XP for Folds Contract
;; Awards skill points for towel origami and fabric folding mastery

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-ITEM-TYPE (err u201))
(define-constant ERR-INSUFFICIENT-XP (err u202))
(define-constant ERR-MAX-LEVEL-REACHED (err u203))
(define-constant ERR-INVALID-LEVEL (err u204))

;; Item types
(define-constant ITEM-SOCK u1)
(define-constant ITEM-SHIRT u2)
(define-constant ITEM-TOWEL u3)
(define-constant ITEM-SHEET u4)

;; Base XP rewards per item type
(define-constant XP-SOCK-BASE u5)
(define-constant XP-SHIRT-BASE u15)
(define-constant XP-TOWEL-BASE u30)
(define-constant XP-SHEET-BASE u75)

;; Mastery bonuses per level
(define-constant MASTERY-SOCK u2)
(define-constant MASTERY-SHIRT u5)
(define-constant MASTERY-TOWEL u10)
(define-constant MASTERY-SHEET u25)

;; Level thresholds
(define-constant MAX-LEVEL u50)
(define-constant XP-PER-LEVEL u100)

;; Rank thresholds
(define-constant RANK-NOVICE-MAX u5)
(define-constant RANK-APPRENTICE-MAX u10)
(define-constant RANK-JOURNEYMAN-MAX u20)
(define-constant RANK-WARRIOR-MAX u35)

;; Data variables
(define-data-var total-folds uint u0)
(define-data-var total-xp-distributed uint u0)
(define-data-var highest-level-achieved uint u1)

;; Data maps
(define-map player-progress
  principal
  {
    current-level: uint,
    total-xp: uint,
    xp-to-next-level: uint,
    total-folds: uint,
    sock-folds: uint,
    shirt-folds: uint,
    towel-folds: uint,
    sheet-folds: uint,
    skill-points-available: uint,
    last-fold-block: uint
  }
)

(define-map player-mastery
  { player: principal, item-type: uint }
  {
    mastery-level: uint,
    total-folds: uint,
    perfect-folds: uint,
    combo-count: uint,
    highest-combo: uint
  }
)

(define-map fold-history
  uint
  {
    player: principal,
    item-type: uint,
    xp-earned: uint,
    was-perfect: bool,
    combo-multiplier: uint,
    block-height: uint
  }
)

(define-map player-achievements
  { player: principal, achievement-id: uint }
  {
    unlocked: bool,
    unlocked-at-block: uint,
    bonus-xp-earned: uint
  }
)

(define-map player-rank
  principal
  (string-ascii 30)
)

;; Private functions

;; Calculate XP needed for next level
(define-private (calculate-xp-for-level (level uint))
  (* level XP-PER-LEVEL)
)

;; Get base XP for item type
(define-private (get-base-xp (item-type uint))
  (if (is-eq item-type ITEM-SHEET)
    XP-SHEET-BASE
    (if (is-eq item-type ITEM-TOWEL)
      XP-TOWEL-BASE
      (if (is-eq item-type ITEM-SHIRT)
        XP-SHIRT-BASE
        XP-SOCK-BASE
      )
    )
  )
)

;; Get mastery bonus for item type
(define-private (get-mastery-bonus (item-type uint))
  (if (is-eq item-type ITEM-SHEET)
    MASTERY-SHEET
    (if (is-eq item-type ITEM-TOWEL)
      MASTERY-TOWEL
      (if (is-eq item-type ITEM-SHIRT)
        MASTERY-SHIRT
        MASTERY-SOCK
      )
    )
  )
)

;; Calculate total XP with mastery bonus
(define-private (calculate-fold-xp (item-type uint) (mastery-level uint) (combo-multiplier uint))
  (let
    (
      (base-xp (get-base-xp item-type))
      (mastery-bonus (* (get-mastery-bonus item-type) mastery-level))
      (total-base (+ base-xp mastery-bonus))
    )
    (* total-base combo-multiplier)
  )
)

;; Determine player rank based on level
(define-private (get-rank-for-level (level uint))
  (if (<= level RANK-NOVICE-MAX)
    "Laundry Novice"
    (if (<= level RANK-APPRENTICE-MAX)
      "Fold Apprentice"
      (if (<= level RANK-JOURNEYMAN-MAX)
        "Fabric Journeyman"
        (if (<= level RANK-WARRIOR-MAX)
          "Wash Warrior"
          "Legendary Launderer"
        )
      )
    )
  )
)

;; Initialize player progress
(define-private (init-player-progress (player principal))
  (if (is-none (map-get? player-progress player))
    (begin
      (map-set player-progress player
        {
          current-level: u1,
          total-xp: u0,
          xp-to-next-level: (calculate-xp-for-level u1),
          total-folds: u0,
          sock-folds: u0,
          shirt-folds: u0,
          towel-folds: u0,
          sheet-folds: u0,
          skill-points-available: u0,
          last-fold-block: u0
        }
      )
      (map-set player-rank player "Laundry Novice")
      true
    )
    true
  )
)

;; Initialize mastery for item type
(define-private (init-mastery (player principal) (item-type uint))
  (if (is-none (map-get? player-mastery { player: player, item-type: item-type }))
    (map-set player-mastery { player: player, item-type: item-type }
      {
        mastery-level: u1,
        total-folds: u0,
        perfect-folds: u0,
        combo-count: u0,
        highest-combo: u0
      }
    )
    true
  )
)

;; Public functions

;; Record a fold and award XP
(define-public (record-fold (item-type uint) (is-perfect bool))
  (let
    (
      (player tx-sender)
      (fold-id (var-get total-folds))
    )
    ;; Validate item type
    (asserts! (or (is-eq item-type ITEM-SOCK)
                  (or (is-eq item-type ITEM-SHIRT)
                      (or (is-eq item-type ITEM-TOWEL)
                          (is-eq item-type ITEM-SHEET))))
              ERR-INVALID-ITEM-TYPE)
    
    ;; Initialize player data
    (init-player-progress player)
    (init-mastery player item-type)
    
    (let
      (
        (progress (unwrap! (map-get? player-progress player) ERR-NOT-AUTHORIZED))
        (mastery (unwrap! (map-get? player-mastery { player: player, item-type: item-type }) ERR-NOT-AUTHORIZED))
        (combo-mult (if is-perfect (+ (get combo-count mastery) u1) u1))
        (xp-earned (calculate-fold-xp item-type (get mastery-level mastery) combo-mult))
        (new-total-xp (+ (get total-xp progress) xp-earned))
        (current-level (get current-level progress))
        (xp-needed (calculate-xp-for-level (+ current-level u1)))
      )
      ;; Update mastery
      (map-set player-mastery { player: player, item-type: item-type }
        (merge mastery {
          total-folds: (+ (get total-folds mastery) u1),
          perfect-folds: (if is-perfect (+ (get perfect-folds mastery) u1) (get perfect-folds mastery)),
          combo-count: (if is-perfect (+ (get combo-count mastery) u1) u0),
          highest-combo: (if (> combo-mult (get highest-combo mastery)) combo-mult (get highest-combo mastery))
        })
      )
      
      ;; Check for level up
      (let
        (
          (did-level-up (>= new-total-xp xp-needed))
          (new-level (if did-level-up (+ current-level u1) current-level))
          (skill-points-gained (if did-level-up u1 u0))
        )
        ;; Update progress
        (map-set player-progress player
          (merge progress {
            current-level: new-level,
            total-xp: new-total-xp,
            xp-to-next-level: (calculate-xp-for-level (+ new-level u1)),
            total-folds: (+ (get total-folds progress) u1),
            sock-folds: (if (is-eq item-type ITEM-SOCK) (+ (get sock-folds progress) u1) (get sock-folds progress)),
            shirt-folds: (if (is-eq item-type ITEM-SHIRT) (+ (get shirt-folds progress) u1) (get shirt-folds progress)),
            towel-folds: (if (is-eq item-type ITEM-TOWEL) (+ (get towel-folds progress) u1) (get towel-folds progress)),
            sheet-folds: (if (is-eq item-type ITEM-SHEET) (+ (get sheet-folds progress) u1) (get sheet-folds progress)),
            skill-points-available: (+ (get skill-points-available progress) skill-points-gained),
            last-fold-block: stacks-block-height
          })
        )
        
        ;; Update rank if leveled up
        (if did-level-up
          (begin
            (map-set player-rank player (get-rank-for-level new-level))
            (if (> new-level (var-get highest-level-achieved))
              (var-set highest-level-achieved new-level)
              true
            )
          )
          true
        )
        
        ;; Record fold history
        (map-set fold-history fold-id
          {
            player: player,
            item-type: item-type,
            xp-earned: xp-earned,
            was-perfect: is-perfect,
            combo-multiplier: combo-mult,
            block-height: stacks-block-height
          }
        )
        
        ;; Update global counters
        (var-set total-folds (+ fold-id u1))
        (var-set total-xp-distributed (+ (var-get total-xp-distributed) xp-earned))
        
        (ok { fold-id: fold-id, xp-earned: xp-earned, new-level: new-level, leveled-up: did-level-up })
      )
    )
  )
)

;; Spend skill points to increase mastery
(define-public (upgrade-mastery (item-type uint))
  (let
    (
      (player tx-sender)
      (progress (unwrap! (map-get? player-progress player) ERR-NOT-AUTHORIZED))
      (mastery (unwrap! (map-get? player-mastery { player: player, item-type: item-type }) ERR-NOT-AUTHORIZED))
    )
    (asserts! (>= (get skill-points-available progress) u1) ERR-INSUFFICIENT-XP)
    
    ;; Deduct skill point and increase mastery
    (map-set player-progress player
      (merge progress {
        skill-points-available: (- (get skill-points-available progress) u1)
      })
    )
    (map-set player-mastery { player: player, item-type: item-type }
      (merge mastery {
        mastery-level: (+ (get mastery-level mastery) u1)
      })
    )
    
    (ok (+ (get mastery-level mastery) u1))
  )
)

;; Read-only functions

;; Get player progress
(define-read-only (get-player-progress (player principal))
  (map-get? player-progress player)
)

;; Get player rank
(define-read-only (get-player-rank (player principal))
  (map-get? player-rank player)
)

;; Get mastery for item type
(define-read-only (get-mastery-level (player principal) (item-type uint))
  (map-get? player-mastery { player: player, item-type: item-type })
)

;; Get fold details
(define-read-only (get-fold-details (fold-id uint))
  (map-get? fold-history fold-id)
)

;; Get total folds
(define-read-only (get-total-folds)
  (ok (var-get total-folds))
)

;; Get total XP distributed
(define-read-only (get-total-xp-distributed)
  (ok (var-get total-xp-distributed))
)

;; Get highest level achieved globally
(define-read-only (get-highest-level-achieved)
  (ok (var-get highest-level-achieved))
)

;; Calculate XP progress percentage
(define-read-only (get-level-progress (player principal))
  (match (map-get? player-progress player)
    progress
      (let
        (
          (current-xp (get total-xp progress))
          (current-level (get current-level progress))
          (xp-for-current (if (> current-level u1) (calculate-xp-for-level current-level) u0))
          (xp-for-next (calculate-xp-for-level (+ current-level u1)))
          (xp-in-level (- current-xp xp-for-current))
          (xp-needed (- xp-for-next xp-for-current))
        )
        (if (> xp-needed u0)
          (ok (/ (* xp-in-level u100) xp-needed))
          (ok u100)
        )
      )
    (ok u0)
  )
)

;; title: xp-for-folds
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

