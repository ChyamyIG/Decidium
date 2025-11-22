# Decidium - Community-Owned DAO Governance Protocol

Decidium is a decentralized autonomous organization (DAO) governance framework built on Stacks, enabling Bitcoin-backed communities to make decisions, manage treasuries, and execute coordinated actions through democratic voting mechanisms.

## Overview

Decidium leverages Stacks' Bitcoin settlement layer to create trustless, transparent governance infrastructure for community-owned projects. Members stake STX tokens to gain voting power, propose governance actions, and vote on community initiatives—all secured by Bitcoin's immutability.

## Features

**Token-Based Voting**: Members stake STX tokens to obtain voting power proportional to their stake. One token equals one vote on proposals.

**Proposal System**: Community members with sufficient stake (1M microSTX minimum) can create proposals with custom descriptions and action types including transfers, parameter changes, and protocol upgrades.

**Democratic Voting**: Each proposal runs for approximately 7 days (~1008 blocks). Members can vote "for" or "against" using their staked tokens. Winners are determined by majority vote.

**Transparent Tracking**: All proposals, votes, and outcomes are immutably recorded on the Stacks blockchain, ensuring full auditability and preventing vote manipulation.

**Flexible Treasury Management**: The governance treasury can hold and distribute funds based on approved proposals, with all transactions recorded on-chain.

**Stake Flexibility**: Members can stake and unstake their tokens at any time (subject to locking mechanisms for active proposals in future versions).

## Contract Functions

### Public Functions

`create-proposal (title description action-type)` - Create a new governance proposal. Requires minimum staking power.

`stake (amount)` - Stake STX tokens to gain voting power and DAO membership.

`vote (proposal-id choice)` - Cast a vote ("for" or "against") on an active proposal.

`finalize-proposal (proposal-id)` - Finalize voting after the proposal period ends. Results are recorded.

`unstake (amount)` - Withdraw staked STX tokens.

### Read-Only Functions

`get-proposal (proposal-id)` - Retrieve proposal details and vote counts.

`get-vote (proposal-id voter)` - Check how a specific member voted.

`get-member-stake (member)` - View a member's current stake and join date.

`get-total-staked` - View total STX locked in the DAO.

`get-proposal-counter` - View total number of proposals created.

## Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/ChyamyIG/decidium.git
cd decidium
```

2. Install Stacks CLI:
```bash
brew install stacks-cli
```

3. Deploy the contract to Stacks testnet or mainnet.

### Basic Usage

**Step 1: Stake Tokens**
```
(contract-call? .decidium stake u1000000)
```

**Step 2: Create a Proposal**
```
(contract-call? .decidium create-proposal 
  "Community Fund Allocation" 
  "Allocate 100 STX from treasury to marketing" 
  "transfer")
```

**Step 3: Vote**
```
(contract-call? .decidium vote u0 "for")
```

**Step 4: Finalize**
```
(contract-call? .decidium finalize-proposal u0)
```

## Architecture

**Smart Contract**: Core governance logic written in Clarity, enabling trustless voting and treasury management.

**Bitcoin Settlement**: All proposals and votes are finalized on the Stacks blockchain with Bitcoin-backed security.

**On-Chain Storage**: Proposals, votes, and member stakes are permanently stored on-chain for full transparency.

## Security Considerations

- **One-Member-One-Vote**: Voting power is tied to token stake, preventing Sybil attacks through economic cost.
- **Time-Locked Voting**: Proposals have fixed voting periods to prevent manipulation.
- **Immutable Records**: All governance decisions are permanently recorded on the Stacks blockchain.
- **Access Control**: Only staked members can vote or create proposals.

## Roadmap

- Vote delegation and proxy voting
- Multi-signature execution for critical proposals
- Treasury spending limits and vesting schedules
- Integration with Bitcoin DeFi protocols
- Mobile-friendly governance dashboard
- Multi-sig treasury management

## Contributing

Contributions are welcome! Please submit issues and pull requests to improve Decidium.
