# Blockchain-Based Public Homeless Services and Housing System

## Overview

This system provides a decentralized platform for coordinating homeless services and housing assistance through blockchain technology. It ensures transparency, accountability, and efficient resource allocation across multiple service providers.

## System Components

### 1. Shelter Bed Management Contract (`shelter-beds.clar`)
- Tracks available bed capacity across shelters
- Manages intake processes and bed assignments
- Monitors occupancy rates and availability
- Handles emergency bed reservations

### 2. Street Outreach Coordination Contract (`street-outreach.clar`)
- Coordinates outreach teams and their assignments
- Tracks service delivery to unsheltered individuals
- Manages resource distribution and follow-up services
- Records engagement outcomes and referrals

### 3. Transitional Housing Program Contract (`transitional-housing.clar`)
- Manages temporary housing placements
- Coordinates support services and case management
- Tracks progress toward permanent housing goals
- Handles program eligibility and assessments

### 4. Homeless Prevention Assistance Contract (`prevention-assistance.clar`)
- Provides rental assistance to prevent evictions
- Manages emergency financial aid distribution
- Tracks intervention outcomes and success rates
- Coordinates with landlords and utility companies

### 5. Permanent Supportive Housing Contract (`supportive-housing.clar`)
- Manages long-term housing with wraparound services
- Coordinates mental health and substance abuse support
- Tracks housing stability and service utilization
- Handles lease management and tenant support

## Key Features

- **Transparency**: All transactions and service delivery recorded on blockchain
- **Accountability**: Immutable records of resource allocation and outcomes
- **Coordination**: Seamless integration between different service providers
- **Privacy**: Personal information protected while maintaining service continuity
- **Efficiency**: Automated processes reduce administrative overhead

## Data Types

### Client Information
- Unique client ID (anonymized)
- Service eligibility status
- Current housing status
- Service history and outcomes

### Service Providers
- Provider registration and credentials
- Service capacity and availability
- Performance metrics and ratings
- Resource allocation tracking

### Housing Units
- Unit availability and specifications
- Occupancy status and history
- Maintenance and inspection records
- Accessibility features and requirements

## Security and Privacy

- Client personal information is hashed and encrypted
- Only authorized service providers can access relevant data
- Audit trails maintain accountability without compromising privacy
- Emergency access protocols for critical situations

## Getting Started

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `npm test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract workflows
- Edge case testing for error handling
- Performance testing for scalability

## Contributing

Please read PR-DETAILS.md for contribution guidelines and development workflow.
