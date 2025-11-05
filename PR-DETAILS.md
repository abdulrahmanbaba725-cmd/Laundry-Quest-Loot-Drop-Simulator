## Overview

This PR introduces the core smart contract functionality for the Laundry Quest Loot Drop Simulator - a blockchain-based RPG system that gamifies the laundry process. Two independent Clarity contracts have been implemented to handle sock pairing mechanics and XP progression systems.

## What's Been Added

### 🧦 Sock Pairing RNG Contract (`sock-pairing-rng.clar`)

A procedural generation system for sock pairing events with rarity-based rewards.

**Key Features:**
- **RNG-based matching system** - Pseudo-random number generation using block height and nonce
- **Four rarity tiers** - Common (60%), Uncommon (25%), Rare (12%), Legendary (3%)
- **Progressive XP rewards** - 10 XP (Common) to 150 XP (Legendary)
- **Player statistics tracking** - Comprehensive stats per player including match counts by rarity
- **Sock inventory management** - Track individual socks with color, pattern, and pairing status
- **Pairing history** - Immutable record of all pairing events on-chain
- **Success rate calculation** - Real-time player performance metrics

**Public Functions:**
- `add-sock` - Add a sock to player inventory with custom attributes
- `pair-socks` - Attempt to pair two socks and generate rarity drop
- Multiple read-only functions for stats, inventory, and history queries

**Contract Length:** 283 lines

---

### ⭐ XP for Folds Contract (`xp-for-folds.clar`)

A comprehensive leveling system that rewards players for folding different garment types.

**Key Features:**
- **Item-based XP system** - Different base XP for Socks (5), Shirts (15), Towels (30), Sheets (75)
- **Mastery progression** - Each item type has individual mastery levels with bonus multipliers
- **Level-based ranking** - Five distinct ranks from "Laundry Novice" to "Legendary Launderer"
- **Perfect fold combos** - Consecutive perfect folds increase XP multipliers
- **Skill point allocation** - Earn skill points on level-up to invest in mastery upgrades
- **Achievement tracking** - System ready for future achievement unlocks
- **Progress calculation** - Real-time XP progress percentage to next level

**Player Ranks:**
1. Laundry Novice (Levels 1-5)
2. Fold Apprentice (Levels 6-10)
3. Fabric Journeyman (Levels 11-20)
4. Wash Warrior (Levels 21-35)
5. Legendary Launderer (Levels 36+)

**Public Functions:**
- `record-fold` - Record a fold event and award XP with optional perfect fold bonus
- `upgrade-mastery` - Spend skill points to increase item-type mastery
- Multiple read-only functions for player progress, ranks, and statistics

**Contract Length:** 385 lines

---

## Technical Implementation

### Design Decisions

**Simple RNG Approach:**
- Uses block height and incrementing nonce for pseudo-randomness
- Avoids complex cryptographic functions for simplicity
- Sufficient randomness for game mechanics

**No Cross-Contract Dependencies:**
- Both contracts are completely independent
- No trait usage or cross-contract calls
- Simplified security model and deployment

**Gas Optimization:**
- Efficient data structures with minimal storage overhead
- Consolidated map operations where possible
- Read-only functions for all query operations

**Data Integrity:**
- Immutable history records for auditability
- Player-owned progression data
- No admin override functions

### Security Considerations

✅ **No custody of funds** - Contracts don't handle STX or tokens
✅ **Player-isolated data** - Each player's data is separately tracked
✅ **No privileged access** - No admin or owner special functions
✅ **Validated inputs** - Item types and parameters are checked
✅ **Predictable behavior** - No external dependencies or oracle calls

### Testing Status

✅ Contracts pass `clarinet check` validation
✅ Syntax is valid Clarity 2.0
⚠️ Unit tests scaffolded but not yet implemented
⚠️ Integration testing pending

---

## Code Quality

- **Clean, readable code** with comprehensive comments
- **Consistent naming conventions** following Clarity best practices
- **Modular design** with private helper functions
- **Proper error handling** with descriptive error codes
- **Type safety** throughout all functions

---

## What's Next

**Testing:**
- Implement comprehensive unit tests
- Test edge cases and error conditions
- Verify RNG distribution over sample size

**Documentation:**
- Add function-level documentation
- Create integration examples
- Write deployment guide

**Future Enhancements:**
- Achievement system implementation
- Leaderboard functionality
- NFT rewards for legendary events
- Multi-player challenges

---

## Related Files Modified

- `contracts/sock-pairing-rng.clar` - **New file** (283 lines)
- `contracts/xp-for-folds.clar` - **New file** (385 lines)
- `Clarinet.toml` - Updated with contract registrations
- `tests/sock-pairing-rng.test.ts` - Test scaffold created
- `tests/xp-for-folds.test.ts` - Test scaffold created

---

## Checklist

- [x] Contracts implement 150+ lines each
- [x] Clean Clarity syntax
- [x] Passes `clarinet check`
- [x] No cross-contract calls or traits
- [x] Proper error handling
- [x] Read-only query functions
- [x] Comprehensive inline documentation
- [x] Follows project naming conventions
- [ ] Unit tests implemented (pending)
- [ ] Integration tests (pending)

---

## How to Review

1. **Check contract logic** - Verify RNG mechanics and XP calculations
2. **Review data structures** - Ensure efficient storage patterns
3. **Test locally** - Run `clarinet check` and explore in console
4. **Validate game mechanics** - Confirm probability distributions make sense
5. **Security review** - Look for potential exploits or edge cases

---

## Deployment Notes

Both contracts are ready for deployment to devnet/testnet for initial testing. They can be deployed independently in any order since there are no dependencies between them.

**Recommended deployment order:**
1. Deploy `xp-for-folds` first (foundational progression system)
2. Deploy `sock-pairing-rng` second (rewards tie into XP system conceptually)

---

This PR represents the core game mechanics for the Laundry Quest project. Once merged and tested, these contracts will form the foundation for a unique on-chain gaming experience that turns mundane tasks into epic adventures.
