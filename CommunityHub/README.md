# CommunityHub 🏛️

A decentralized community management platform built on Stacks blockchain, enabling self-governed communities with influence-based decision making and transparent contribution systems.

## Overview

CommunityHub empowers communities to organize, govern, and thrive in a decentralized environment. Members build influence through meaningful contributions, quality discussions, and community engagement. The platform features a sophisticated influence scoring system that ensures authentic participation and fair governance.

## Features

### Core Functionality
- **Member Registration**: Join communities with personalized profiles
- **Discussion Threads**: Create and participate in community discussions
- **Member Following**: Build networks within the community
- **Thread Voting**: Upvote quality content and discussions
- **STX Contributions**: Support valuable community contributors
- **Influence System**: Earn governance weight through authentic participation

### Influence Algorithm
Member influence scores are calculated using:
- **Content Creation**: 10 points per discussion thread created
- **Community Building**: 5 points per follower gained
- **Economic Recognition**: Points based on contributions received (1 point per 1 STX)
- **Stake Representation**: Points based on STX balance holdings
- **Engagement Duration**: Bonus points for sustained community participation

## Smart Contract Functions

### Public Functions

#### Community Management
```clarity
(join-community (display-name (string-ascii 50)) (member-description (string-utf8 500)))
```
Register as a community member with display name and description.

#### Content & Discussion
```clarity
(create-thread (discussion-content (string-utf8 2000)))
```
Start a new discussion thread in the community.

#### Community Engagement
```clarity
(follow-member (member-to-follow principal))
(upvote-thread (thread-id uint))
(contribute-to-thread (thread-id uint) (contribution-amount uint))
```
Follow members, vote on threads, and contribute STX to valuable discussions.

### Read-Only Functions

#### Data Retrieval
```clarity
(get-member-profile (member principal))
(get-thread (thread-id uint))
(get-member-statistics (member principal))
(is-following (follower principal) (following principal))
(has-upvoted-thread (thread-id uint) (member principal))
```

## Data Structures

### Member Profile
- Display name (community identifier)
- Member description
- Influence score
- Discussion statistics
- Follow network metrics
- Registration timestamp
- Verification status

### Discussion Threads
- Thread creator address
- Discussion content
- Engagement metrics (upvotes, shares)
- Contributions received
- Creation timestamp
- Pin status

### Member Statistics
- Contributions sent/received
- STX balance weight
- Community engagement duration

## Getting Started

### Prerequisites
- Stacks wallet with STX balance
- Basic understanding of community governance
- Access to Stacks blockchain network

### Deployment
1. Deploy CommunityHub contract to Stacks blockchain
2. Configure community parameters
3. Members can register and begin participating

## Community Governance Model

CommunityHub enables democratic community management through:
- **Influence-Weighted Decisions**: Higher influence members have greater governance impact
- **Transparent Contributions**: All financial support is recorded on-chain
- **Merit-Based Recognition**: Quality content creators gain influence naturally
- **Economic Incentives**: Contributors are directly rewarded by the community

## Security Features

- **Input Validation**: All parameters are thoroughly validated
- **Duplicate Prevention**: No double voting or following allowed
- **Secure Transfers**: Atomic STX transactions with comprehensive error handling
- **Authorization Checks**: Member verification required for all interactions
- **Influence Verification**: Multi-factor scoring prevents manipulation

## Economic Model

The platform creates sustainable community value through:
- **Direct Support**: Members contribute STX directly to valuable content creators
- **Influence Building**: Quality participation increases governance weight
- **Network Effects**: Following relationships strengthen community bonds
- **Stake Recognition**: STX holders gain additional influence in decisions

## Use Cases

### Community Types
- **DAOs**: Decentralized autonomous organization governance
- **Project Communities**: Open source project coordination
- **Interest Groups**: Topic-focused discussion communities
- **Local Communities**: Geographic community organization
- **Professional Networks**: Industry-specific networking

### Governance Applications
- Proposal discussions and voting
- Resource allocation decisions
- Community rule establishment
- Conflict resolution processes
- Strategic planning initiatives

## Developer Documentation

### Error Codes
- `u100`: Owner-only operation attempted
- `u101`: Requested resource not found
- `u102`: Unauthorized access attempt
- `u103`: Invalid input parameters provided
- `u104`: Resource already exists

### Events and Monitoring
The contract emits events for all major state changes, enabling:
- Real-time community activity monitoring
- Influence score tracking
- Contribution flow analysis
- Member engagement metrics

## Security Considerations

- All community interactions are immutable and transparent
- Member privacy is maintained while ensuring accountability
- Economic incentives align individual and community interests
- Influence scoring prevents centralized control
- Open source code enables community audit
