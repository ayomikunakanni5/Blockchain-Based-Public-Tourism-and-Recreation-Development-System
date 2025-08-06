# Blockchain-Based Public Tourism and Recreation Development System

## Overview

This system provides a decentralized platform for managing public tourism and recreation development through five interconnected smart contracts on the Stacks blockchain. The system enables transparent, efficient, and secure management of tourism operations, business licensing, safety services, and cultural heritage preservation.

## System Architecture

### Core Contracts

1. **Tourism Promotion & Marketing Contract** (`tourism-promotion.clar`)
    - Manages promotional campaigns and marketing activities
    - Tracks attraction ratings and visitor feedback
    - Handles marketing budget allocation and spending

2. **Visitor Center & Attraction Management Contract** (`visitor-center.clar`)
    - Manages visitor centers and tourist attractions
    - Tracks operating hours, capacity, and visitor statistics
    - Handles facility maintenance and updates

3. **Tourism Business Licensing Contract** (`business-licensing.clar`)
    - Issues and manages licenses for tourism businesses
    - Tracks license status, renewals, and compliance
    - Manages different business categories (hotels, restaurants, tour operators)

4. **Tourist Safety & Emergency Services Contract** (`safety-emergency.clar`)
    - Provides emergency assistance coordination
    - Manages safety alerts and incident reporting
    - Tracks emergency response times and outcomes

5. **Cultural Heritage Site Preservation Contract** (`heritage-preservation.clar`)
    - Manages cultural and historic sites
    - Tracks preservation status and maintenance activities
    - Handles site access permissions and visitor guidelines

## Key Features

- **Decentralized Governance**: All operations are transparent and recorded on-chain
- **Multi-stakeholder Access**: Different permission levels for administrators, businesses, and visitors
- **Real-time Monitoring**: Track all tourism activities and metrics in real-time
- **Automated Compliance**: Smart contract enforcement of regulations and standards
- **Emergency Response**: Integrated safety and emergency management system

## Data Structures

### Common Data Types
- **Principal**: Stacks addresses for users and contracts
- **Uint**: Numeric values for IDs, ratings, capacities, etc.
- **String-ascii**: Text data for names, descriptions, and messages
- **Boolean**: Status flags and permissions

### Key Maps and Variables
- Attraction registry with ratings and capacity
- Business license database with status tracking
- Emergency incident log with response tracking
- Heritage site registry with preservation status
- Marketing campaign tracking with budget management

## Error Handling

Each contract implements comprehensive error handling with specific error codes:
- `ERR-NOT-AUTHORIZED` (u100): Insufficient permissions
- `ERR-NOT-FOUND` (u101): Resource does not exist
- `ERR-INVALID-INPUT` (u102): Invalid parameter values
- `ERR-ALREADY-EXISTS` (u103): Duplicate resource creation
- `ERR-INSUFFICIENT-FUNDS` (u104): Inadequate balance for operation

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation
\`\`\`bash
git clone <repository-url>
cd tourism-blockchain-system
npm install
clarinet check
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Register a New Attraction
\`\`\`clarity
(contract-call? .visitor-center register-attraction
"Grand Canyon Visitor Center"
"Main visitor center with exhibits"
u500
u8
u18)
\`\`\`

### Issue Business License
\`\`\`clarity
(contract-call? .business-licensing issue-license
'SP1EXAMPLE...
"hotel"
"Grand Hotel"
u365)
\`\`\`

### Report Emergency Incident
\`\`\`clarity
(contract-call? .safety-emergency report-incident
u1
"medical"
"Tourist injury at trail marker 5"
u3)
\`\`\`

## Security Considerations

- All administrative functions require proper authorization
- Input validation prevents malicious data entry
- Emergency functions have priority access patterns
- Financial operations include balance checks and limits

## Contributing

Please read the PR-DETAILS.md file for contribution guidelines and development standards.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
