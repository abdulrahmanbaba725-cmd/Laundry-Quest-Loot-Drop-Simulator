# Laundry Quest Loot Drop Simulator

## 🧺 Overview

**Laundry Quest Loot Drop Simulator** is a blockchain-based RPG system that transforms the mundane task of doing laundry into an epic adventure. Built on the Stacks blockchain using Clarity smart contracts, this project gamifies every step of the laundry process—from the hamper to perfectly folded clothes.

## 🎮 Concept

Turn your laundry routine into a rewarding quest! The system tracks two key gameplay mechanics:

1. **Sock Pairing RNG** - Experience the thrill of procedurally generated rare matching events when pairing socks
2. **XP for Folds** - Earn skill points and level up through the art of towel origami and fabric folding mastery

## 🎯 Features

### Sock Pairing RNG System
- Procedurally generated matching events with rarity tiers
- Track successful sock pairs and rare matching combinations
- Random number generation for determining match quality
- Legendary sock pair achievements
- Statistical tracking of pairing success rates

### XP & Leveling System
- Earn experience points for each successful fold
- Progressive skill levels with increasing requirements
- Different XP rewards based on item complexity:
  - Towels: High XP (master the fold)
  - Shirts: Medium XP
  - Socks: Base XP
  - Sheets: Epic XP rewards
- Achievement milestones and rank progression
- Skill tree system for specialized folding techniques

## 🔧 Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest
- **Version Control**: Git

## 📁 Project Structure

```
Laundry-Quest-Loot-Drop-Simulator/
├── contracts/
│   ├── sock-pairing-rng.clar      # Sock matching RNG mechanics
│   └── xp-for-folds.clar          # XP and leveling system
├── tests/                          # Contract tests
├── settings/                       # Network configurations
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml                   # Project configuration
├── package.json                    # Dependencies
└── README.md                       # This file
```

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Smart contract development tool
- Node.js (v16+)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/abdulrahmanbaba725-cmd/Laundry-Quest-Loot-Drop-Simulator.git
cd Laundry-Quest-Loot-Drop-Simulator
```

2. Install dependencies:
```bash
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

### Running Tests

```bash
npm test
```

### Deployment

Deploy to Devnet for local testing:
```bash
clarinet integrate
```

## 📜 Smart Contracts

### sock-pairing-rng.clar

The Sock Pairing RNG contract handles:
- Generating random matching events for sock pairs
- Tracking rarity tiers (Common, Uncommon, Rare, Legendary)
- Recording successful matches and player statistics
- Calculating match probability and drop rates
- Managing sock inventory and pairing history

### xp-for-folds.clar

The XP for Folds contract manages:
- Experience point allocation based on fold type
- Player level progression and ranking
- Skill point distribution
- Achievement tracking and unlocks
- Fold multipliers and combo bonuses
- Mastery levels for different garment types

## 🎲 Game Mechanics

### Sock Pairing System

Players attempt to pair socks with varying degrees of success:

- **Common Match** (60% chance): 10 XP
- **Uncommon Match** (25% chance): 25 XP + bonus loot
- **Rare Match** (12% chance): 50 XP + rare sock pattern
- **Legendary Match** (3% chance): 150 XP + mythical sock unlock

### Folding XP System

Different items provide varying XP rewards:

| Item Type | Base XP | Mastery Bonus |
|-----------|---------|---------------|
| Sock      | 5       | +2 per level  |
| Shirt     | 15      | +5 per level  |
| Towel     | 30      | +10 per level |
| Sheet     | 75      | +25 per level |

### Level Progression

Players advance through ranks:
1. **Laundry Novice** (Level 1-5)
2. **Fold Apprentice** (Level 6-10)
3. **Fabric Journeyman** (Level 11-20)
4. **Wash Warrior** (Level 21-35)
5. **Legendary Launderer** (Level 36+)

## 🔐 Security Considerations

- All contracts are non-custodial
- No cross-contract calls for simplified security model
- Immutable game logic stored on-chain
- Player progression tracked transparently
- No admin functions that can modify player data

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is open source and available under the MIT License.

## 🎖️ Acknowledgments

- The Stacks community for blockchain infrastructure
- Hiro Systems for Clarinet development tools
- All the laundry heroes who inspired this quest

## 📞 Contact

Project Maintainer: [@abdulrahmanbaba725-cmd](https://github.com/abdulrahmanbaba725-cmd)

---

**Ready to embark on your Laundry Quest? May your socks always match and your folds be legendary!** 🧦✨
