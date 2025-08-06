# Public Construction and Infrastructure Development Smart Contracts

A comprehensive blockchain-based system for managing public construction projects, safety monitoring, maintenance scheduling, permits, and facility management.

## System Overview

This system consists of five interconnected smart contracts that handle different aspects of public construction and infrastructure development:

### 1. Bidding Contract (`bidding-contract.clar`)
- Manages competitive bidding for roads, bridges, and infrastructure projects
- Handles bid submissions, evaluations, and contract awards
- Ensures transparent and fair bidding processes

### 2. Safety Monitoring Contract (`safety-monitoring.clar`)
- Ensures construction sites meet safety standards and regulations
- Tracks safety incidents and compliance scores
- Manages safety inspector assignments and reports

### 3. Maintenance Scheduler Contract (`maintenance-scheduler.clar`)
- Plans and coordinates maintenance of roads, bridges, and utilities
- Schedules routine and emergency maintenance tasks
- Tracks maintenance history and costs

### 4. Permit and Inspection Contract (`permit-inspection.clar`)
- Issues building permits and conducts safety inspections
- Manages permit applications and approval workflows
- Tracks inspection results and compliance status

### 5. Facility Management Contract (`facility-management.clar`)
- Oversees construction of schools, libraries, and government buildings
- Manages project timelines, budgets, and contractor assignments
- Tracks construction progress and milestone completions

## Key Features

- **Transparent Bidding**: All bids are recorded on-chain for transparency
- **Safety Compliance**: Automated safety monitoring and reporting
- **Maintenance Tracking**: Comprehensive maintenance scheduling and history
- **Permit Management**: Streamlined permit issuance and inspection processes
- **Project Oversight**: Complete facility construction management

## Data Types

### Project Types
- `road`: Road construction and maintenance
- `bridge`: Bridge construction and maintenance
- `utility`: Utility infrastructure projects
- `building`: Public building construction

### Status Types
- `pending`: Awaiting action
- `active`: Currently in progress
- `completed`: Successfully finished
- `cancelled`: Project cancelled
- `failed`: Project failed or rejected

## Administrative Roles

- **Contract Owner**: Overall system administrator
- **Project Manager**: Manages specific projects and contracts
- **Safety Inspector**: Conducts safety inspections and monitoring
- **Permit Officer**: Issues permits and conducts inspections
- **Maintenance Coordinator**: Schedules and oversees maintenance

## Getting Started

1. Deploy all five contracts to the Stacks blockchain
2. Initialize each contract with appropriate administrative roles
3. Configure project parameters and safety standards
4. Begin managing construction projects through the system

## Testing

The system includes comprehensive tests using Vitest to ensure all functionality works correctly:

\`\`\`bash
npm test
\`\`\`

## Security Considerations

- All administrative functions require proper authorization
- Input validation prevents invalid data entry
- Error handling ensures system stability
- Access controls protect sensitive operations
