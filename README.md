
## Overview

NewsFi is a decentralized journalism platform built on the Stacks blockchain that rewards verified reporting through transparency and community validation. Journalists can publish articles, stake their reputation on accuracy, and earn rewards when their work is validated by the community. Readers can tip quality journalism, and fact-checkers are incentivized to maintain integrity.

## Core Features

### For Journalists
- **Article Submission**: Publish articles with metadata (title, content hash, category)
- **Reputation Staking**: Stake STX tokens to demonstrate confidence in your reporting
- **Verification Rewards**: Earn rewards when articles pass community validation
- **Profile Management**: Build reputation through verified publications
- **Earnings Tracking**: Monitor total earnings and article performance

### For Readers
- **Article Tipping**: Support quality journalism by tipping verified articles
- **Content Discovery**: Browse articles by status, category, and journalist
- **Verification Participation**: Vote on article accuracy and quality
- **Transparent Metrics**: View article statistics and journalist reputation scores

### For Fact-Checkers
- **Verification System**: Review and vote on article accuracy
- **Incentive Structure**: Earn a share of staked amounts for validation work
- **Quality Control**: Help maintain platform integrity through honest verification

## How It Works

1. **Article Submission**: Journalists submit articles with a content hash and stake STX to back their claims
2. **Verification Period**: Community members and fact-checkers review the article for accuracy
3. **Validation**: Articles receiving sufficient positive votes are marked as verified
4. **Reward Distribution**: Verified articles unlock staked funds plus verification rewards
5. **Community Tipping**: Readers can tip verified articles, supporting quality journalism
6. **Reputation Building**: Journalists build credibility through verified publications

## Economic Model

- **Minimum Stake**: Journalists must stake at least 100 STX per article
- **Verification Threshold**: Articles need 10 positive votes for verification
- **Fact-Checker Rewards**: 10% of staked amount distributed to verifiers
- **Dispute Resolution**: Negative votes can trigger review or rejection
- **Tip Distribution**: 95% to journalist, 5% platform fee for sustainability

## Contract Architecture

The platform consists of a single comprehensive smart contract handling:
- Article lifecycle management (submission, verification, rejection)
- Reputation system for journalists
- Staking and reward distribution mechanisms
- Voting and verification logic
- Tipping functionality with automatic fee distribution
- Administrative controls for platform parameters

## Data Structures

### Articles
- Unique ID, journalist address, content hash
- Title, category, submission timestamp
- Status (pending, verified, rejected)
- Staked amount and verification count
- Total tips received

### Journalist Profiles
- Total articles published
- Verified article count
- Reputation score (verified/total ratio)
- Total earnings across all articles

### Verification Votes
- Voter address linked to article ID
- Vote type (positive/negative)
- Prevents double-voting

## Use Cases

1. **Independent Journalism**: Journalists can publish without traditional gatekeepers while proving credibility
2. **Investigative Reporting**: High-stake articles backed by journalist confidence attract community attention
3. **Citizen Journalism**: Anyone can publish and build reputation through verified reporting
4. **News Wire Alternative**: Decentralized alternative to traditional press release distribution
5. **Academic Research**: Researchers can publish findings with transparent peer review

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd newsfi-platform

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Check contracts
clarinet check

# Run Clarinet console
clarinet console
```

## Testing

The project includes comprehensive tests covering:
- Article submission and validation
- Verification voting mechanics
- Reward distribution logic
- Reputation calculation
- Edge cases and error handling

## Security Considerations

- Articles are identified by content hashes preventing tampering
- Staking requirements prevent spam submissions
- Vote tracking prevents manipulation
- Access controls protect critical functions
- Arithmetic overflow protection in all calculations

## Future Enhancements

- Multi-signature verification for high-impact articles
- Category-specific verification requirements
- Journalist collaboration features
- Decentralized content storage integration
- Advanced reputation algorithms
- Subscription models for readers

## License

MIT License

## Contributing

Contributions are welcome! Please submit issues and pull requests following the standard GitHub workflow.

## Contact

For questions or support, please open an issue in the repository.
