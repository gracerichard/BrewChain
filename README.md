# BrewChain

A decentralized craft brewing reward system that gamifies beer production and recipe development on Stacks blockchain.

## Features

- Brewing batch management with recipe complexity tracking
- Quality-based reward system with bonus multipliers
- Fermentation mechanics with time-based bonuses
- Specialty brew creation for advanced brewers
- Progressive leveling system for recipe mastery
- Comprehensive brewing statistics and analytics

## Smart Contract Functions

### Public Functions
- `start-brewing-batch` - Initialize brewing batch with recipe complexity
- `complete-brewing-batch` - Complete brewing and earn rewards based on quality
- `claim-brewing-rewards` - Claim accumulated brewing tokens
- `start-fermentation` - Begin fermentation process for enhanced rewards
- `complete-fermentation` - Complete fermentation with time-based bonuses
- `create-specialty-brew` - Create specialty brews for bonus rewards

### Read-Only Functions
- `get-brewing-activity-count` - Get total brewing activities for user
- `get-brewing-token-balance` - Get current token balance
- `get-recipe-level` - Get current recipe mastery level
- `get-specialty-count` - Get number of specialty brews created
- `get-fermenting-batch` - Get current fermenting batch amount
- `get-brewery-stats` - Get platform-wide brewing statistics
- `calculate-brewing-reward` - Calculate potential brewing rewards

## Brewing Mechanics
- Recipe complexity affects brewing time requirements
- Quality scores (0-100) provide bonus rewards
- Fermentation adds time-based reward multipliers
- Specialty brews unlock at higher recipe levels
- Early fermentation completion incurs penalties

## Usage

Deploy the contract to create a gamified brewing ecosystem where craft brewers can earn rewards for producing quality beer, developing recipes, and mastering fermentation techniques.

## License

MIT