# Event Ticketing Verification

An anti-fraud blockchain-based ticketing system providing authentic ticket verification, controlled secondary market resale, and comprehensive event access management.

## Overview

This smart contract system eliminates ticket fraud and scalping by creating verifiable, tamper-proof digital tickets. The platform controls the entire ticket lifecycle from issuance to validation, ensuring legitimate access while enabling fair resale mechanisms.

## Features

### Ticket Authentication
- **Unique Ticket Issuance**: Generate cryptographically secure, non-duplicable tickets
- **Ownership Verification**: Blockchain-verified ticket ownership tracking
- **Counterfeit Prevention**: Immutable ticket records prevent forgery
- **Transfer History**: Complete chain of custody for every ticket
- **Authenticity Validation**: Instant verification at event entry points

### Controlled Resale Market
- **Price Cap Enforcement**: Prevent excessive scalping with maximum resale limits
- **Approved Transfers**: Secure peer-to-peer ticket transfers
- **Resale Tracking**: Monitor secondary market transactions
- **Revenue Sharing**: Original event organizers receive resale fees
- **Transfer Restrictions**: Time-based and quantity-based transfer controls

### Event Management
- **Multi-Event Support**: Manage multiple events simultaneously
- **Capacity Control**: Enforce venue capacity limits
- **Tier Management**: Support for different ticket tiers (VIP, general admission, etc.)
- **Dynamic Pricing**: Flexible pricing strategies for different ticket categories
- **Event Status Tracking**: Monitor ticket sales and availability in real-time

### Entry Validation
- **Real-Time Verification**: Instant ticket validation at entry
- **One-Time Use**: Prevent ticket reuse and duplication
- **Access Control**: Grant or revoke access based on ticket status
- **Check-In Tracking**: Record entry timestamps and attendance
- **Duplicate Prevention**: Block multiple entry attempts with same ticket

### Organizer Tools
- **Ticket Minting**: Create and issue tickets for events
- **Sales Dashboard**: Track ticket sales and revenue
- **Refund Management**: Process cancellations and refunds
- **Analytics Access**: View attendance and resale patterns
- **Event Cancellation**: Handle event cancellations with automated refunds

## Smart Contract: ticket-authenticator

The core contract manages ticket issuance, ownership transfers, resale controls, entry validation, and organizer operations.

### Key Functions

#### Ticket Issuance
- `create-event`: Set up new event with ticket parameters
- `mint-ticket`: Issue authenticated tickets to buyers
- `batch-mint-tickets`: Issue multiple tickets efficiently
- `set-ticket-tier`: Configure different ticket categories
- `get-ticket-info`: Retrieve complete ticket details

#### Ownership Management
- `transfer-ticket`: Securely transfer ticket ownership
- `approve-transfer`: Authorize specific ticket transfers
- `get-ticket-owner`: Verify current ticket holder
- `check-ownership`: Validate ticket ownership claims

#### Resale Controls
- `list-ticket-for-resale`: Put ticket on secondary market
- `purchase-resale-ticket`: Buy ticket from resale market
- `set-max-resale-price`: Configure price ceiling
- `cancel-resale-listing`: Remove ticket from resale
- `get-resale-info`: View secondary market details

#### Entry Validation
- `validate-ticket`: Check ticket authenticity at entry
- `check-in-ticket`: Process event entry
- `revoke-ticket`: Invalidate fraudulent or problematic tickets
- `get-check-in-status`: Verify entry completion
- `prevent-duplicate-entry`: Block reentry attempts

#### Organizer Operations
- `withdraw-proceeds`: Collect ticket sale revenue
- `refund-ticket`: Process ticket refunds
- `cancel-event`: Handle event cancellations
- `update-event-capacity`: Adjust venue capacity
- `generate-sales-report`: Access revenue and attendance data

## Technical Specifications

- **Language**: Clarity Smart Contract Language
- **Blockchain**: Stacks Blockchain
- **Token Standard**: STX for transactions
- **Ticket Identifier**: Unique UUID for each ticket
- **Storage**: On-chain maps for events, tickets, and transfers

## Use Cases

1. **Concert Venues**: Large music events with high fraud risk
2. **Sports Events**: Stadium events requiring strict access control
3. **Theater Productions**: Shows with limited seating and resale management
4. **Conferences**: Professional events with tiered access levels
5. **Festivals**: Multi-day events requiring daily entry validation
6. **Private Events**: Exclusive gatherings with strict guest verification

## Benefits

- **Fraud Elimination**: Cryptographic verification prevents counterfeiting
- **Fair Pricing**: Resale caps protect consumers from scalping
- **Organizer Control**: Event creators maintain oversight of secondary market
- **Instant Verification**: Real-time ticket validation at entry
- **Transparency**: Complete ticket history visible to all parties
- **Revenue Recovery**: Organizers profit from secondary sales
- **User Protection**: Buyers guaranteed authentic tickets

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for blockchain interaction
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/adesuaomotosho/Event-ticketing-verification.git

# Navigate to project directory
cd Event-ticketing-verification

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Usage Example

```clarity
;; Create an event
(contract-call? .ticket-authenticator create-event "Concert 2025" u1000 u5000000 u144)

;; Mint a ticket
(contract-call? .ticket-authenticator mint-ticket u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Transfer ticket
(contract-call? .ticket-authenticator transfer-ticket u1 u1 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; List ticket for resale
(contract-call? .ticket-authenticator list-ticket-for-resale u1 u1 u6000000)

;; Validate ticket at entry
(contract-call? .ticket-authenticator validate-ticket u1 u1)

;; Check in at event
(contract-call? .ticket-authenticator check-in-ticket u1 u1)
```

## Security Considerations

- Organizer authentication for event creation and management
- Ownership verification for all transfers
- Resale price validation against caps
- Duplicate entry prevention mechanisms
- Ticket revocation for fraud detection
- Secure revenue withdrawal for organizers
- Time-based transfer restrictions

## Resale Mechanism

The platform implements a controlled resale system:
- Maximum resale price set at event creation
- Organizers receive percentage of resale proceeds
- Transfer history recorded for transparency
- Buyers protected from scalping
- Sellers verified before listing
- Automated escrow for secure transactions

## Integration Options

- **Mobile Apps**: QR code generation and scanning
- **Event Management Platforms**: API integration with existing systems
- **Payment Processors**: Support for multiple payment methods
- **Identity Verification**: KYC integration for high-value events
- **Analytics Dashboards**: Real-time sales and attendance monitoring

## Future Enhancements

- NFT ticket collectibles for memorable events
- Dynamic pricing based on demand
- Loyalty programs for repeat attendees
- Cross-event ticket bundles
- Social features for ticket trading
- Integration with metaverse events
- Augmented reality ticket validation
- AI-powered fraud detection

## Contributing

We welcome contributions from the community! Please see our contributing guidelines for more information.

## License

MIT License - See LICENSE file for details

## Support

For questions or support, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built with Clarity on the Stacks blockchain to eliminate ticket fraud and protect event-goers worldwide.
