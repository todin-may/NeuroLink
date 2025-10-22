# NeuroLink

A comprehensive Clarity smart contract for tracking and managing neurotech research projects on the Stacks blockchain. NeuroLink provides a decentralized platform for registering, funding, and monitoring brain-machine interfaces (BMI), neural implants, and cognitive enhancement research initiatives.

## Overview

NeuroLink is designed to create a transparent, immutable index of neurotech research projects, enabling researchers to register their work, track milestones, manage funding, and demonstrate progress in the rapidly evolving field of neurotechnology.

## Features

- **Project Registration**: Register neurotech research projects across three main categories
  - Brain-Machine Interfaces (BMI)
  - Neural Implants
  - Cognitive Enhancement

- **Status Management**: Track project lifecycle with five distinct statuses
  - Proposed
  - In Progress
  - Completed
  - Paused
  - Cancelled

- **Milestone Tracking**: Create and complete project milestones with timestamps
- **Funding Management**: Track project funding and individual contributor amounts
- **Researcher Profiles**: Automatic tracking of researcher statistics and project history
- **Category Metrics**: Aggregate metrics for each neurotech category
- **Success Rate Tracking**: Record and monitor project success rates (0-100%)
- **Project Deactivation**: Contract owner can deactivate projects when necessary

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Projects
Each project contains:
- Name (up to 100 ASCII characters)
- Description (up to 500 UTF-8 characters)
- Category (BMI, Neural Implant, or Cognitive Enhancement)
- Status (Proposed, In Progress, Completed, Paused, or Cancelled)
- Researcher (principal address)
- Funding amount
- Start block height
- Completion block height (optional)
- Participants count
- Success rate (0-100%)
- Active status (boolean)

#### Milestones
Project milestones include:
- Title (up to 100 ASCII characters)
- Description (up to 300 UTF-8 characters)
- Completion status (boolean)
- Completion block height (optional)

#### Researcher Stats
Automatic tracking of:
- Total projects
- Active projects
- Completed projects
- Total funding received

#### Category Metrics
Aggregate data per category:
- Total projects
- Active projects
- Completed projects
- Total funding
- Average success rate

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Node.js (v14 or higher) recommended for additional tooling

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NeuroLink
```

2. Navigate to the contract directory:
```bash
cd NeuroLink_contract
```

3. Verify the contract syntax:
```bash
clarinet check
```

4. Run the test console:
```bash
clarinet console
```

## Usage Examples

### Register a New Project

```clarity
(contract-call? .NeuroLink register-project
    "Neural Interface Protocol v2"
    u"Advanced BMI system for motor control restoration"
    u1  ;; CATEGORY-BMI
    u1000000  ;; funding-amount in microSTX
    u25  ;; participants-count
)
```

### Update Project Status

```clarity
(contract-call? .NeuroLink update-project-status
    u1  ;; project-id
    u2  ;; STATUS-IN-PROGRESS
)
```

### Add a Milestone

```clarity
(contract-call? .NeuroLink add-milestone
    u1  ;; project-id
    "Phase 1 Complete"
    u"Successfully completed initial testing phase with 95% accuracy"
)
```

### Complete a Milestone

```clarity
(contract-call? .NeuroLink complete-milestone
    u1  ;; project-id
    u1  ;; milestone-id
)
```

### Update Success Rate

```clarity
(contract-call? .NeuroLink update-success-rate
    u1  ;; project-id
    u85  ;; success-rate (85%)
)
```

### Contribute Funding

```clarity
(contract-call? .NeuroLink contribute-funding
    u1  ;; project-id
    u500000  ;; amount in microSTX
)
```

### Query Project Details

```clarity
(contract-call? .NeuroLink get-project u1)
```

### Query Researcher Statistics

```clarity
(contract-call? .NeuroLink get-researcher-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Category Metrics

```clarity
(contract-call? .NeuroLink get-category-metrics u1)  ;; BMI category
```

### Get Total Project Count

```clarity
(contract-call? .NeuroLink get-total-projects)
```

## Contract Functions Documentation

### Public Functions

#### register-project
Registers a new neurotech research project.

**Parameters:**
- `name` (string-ascii 100): Project name
- `description` (string-utf8 500): Project description
- `category` (uint): Category (1=BMI, 2=Neural Implant, 3=Cognitive Enhancement)
- `funding-amount` (uint): Initial funding amount
- `participants-count` (uint): Number of participants

**Returns:** `(ok uint)` - New project ID

**Authorization:** Any principal can register a project

#### update-project-status
Updates the status of an existing project.

**Parameters:**
- `project-id` (uint): Project identifier
- `new-status` (uint): Status code (1-5)

**Returns:** `(ok bool)`

**Authorization:** Only the project researcher

#### add-milestone
Adds a milestone to a project.

**Parameters:**
- `project-id` (uint): Project identifier
- `title` (string-ascii 100): Milestone title
- `description` (string-utf8 300): Milestone description

**Returns:** `(ok uint)` - New milestone ID

**Authorization:** Only the project researcher

#### complete-milestone
Marks a milestone as completed.

**Parameters:**
- `project-id` (uint): Project identifier
- `milestone-id` (uint): Milestone identifier

**Returns:** `(ok bool)`

**Authorization:** Only the project researcher

#### update-success-rate
Updates the success rate of a project.

**Parameters:**
- `project-id` (uint): Project identifier
- `success-rate` (uint): Success rate percentage (0-100)

**Returns:** `(ok bool)`

**Authorization:** Only the project researcher

#### contribute-funding
Contributes additional funding to a project.

**Parameters:**
- `project-id` (uint): Project identifier
- `amount` (uint): Funding amount

**Returns:** `(ok bool)`

**Authorization:** Any principal

#### deactivate-project
Deactivates a project (administrative function).

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** `(ok bool)`

**Authorization:** Only contract owner

### Read-Only Functions

#### get-project
Retrieves project details.

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** `(ok (optional project-data))`

#### get-milestone
Retrieves milestone details.

**Parameters:**
- `project-id` (uint): Project identifier
- `milestone-id` (uint): Milestone identifier

**Returns:** `(ok (optional milestone-data))`

#### get-researcher-stats
Retrieves researcher statistics.

**Parameters:**
- `researcher` (principal): Researcher address

**Returns:** `(ok (optional researcher-stats))`

#### get-category-metrics
Retrieves aggregate metrics for a category.

**Parameters:**
- `category` (uint): Category identifier

**Returns:** `(ok (optional category-metrics))`

#### get-total-projects
Returns the total number of registered projects.

**Returns:** `(ok uint)`

#### get-bmi-projects-count
Returns the count of BMI projects.

**Returns:** `(ok uint)`

#### get-neural-implant-projects-count
Returns the count of Neural Implant projects.

**Returns:** `(ok uint)`

#### get-cognitive-enhancement-projects-count
Returns the count of Cognitive Enhancement projects.

**Returns:** `(ok uint)`

#### get-funding-contribution
Retrieves a contributor's funding amount for a project.

**Parameters:**
- `project-id` (uint): Project identifier
- `contributor` (principal): Contributor address

**Returns:** `(ok (optional contribution-data))`

#### get-milestone-count
Returns the number of milestones for a project.

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** `(ok (optional milestone-counter))`

#### is-project-active
Checks if a project is active.

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** `(ok bool)`

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract NeuroLink
```

3. Test contract functions in the console

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify the deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Review the deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Verify and document the contract address for public use

## Error Codes

The contract uses the following error codes:

- `u100` - ERR-NOT-AUTHORIZED: Caller is not authorized to perform this action
- `u101` - ERR-PROJECT-NOT-FOUND: Project does not exist
- `u102` - ERR-ALREADY-EXISTS: Resource already exists
- `u103` - ERR-INVALID-PARAMS: Invalid parameters provided
- `u104` - ERR-NOT-OWNER: Caller is not the owner
- `u105` - ERR-INVALID-STATUS: Invalid status value provided

## Security Notes

### Access Control

- **Project Registration**: Open to all principals
- **Project Management**: Restricted to project researcher
- **Funding Contributions**: Open to all principals
- **Project Deactivation**: Restricted to contract owner only

### Best Practices

1. **Validate Inputs**: Always validate project categories, status codes, and success rates before calling contract functions
2. **Check Authorization**: Ensure you're calling functions with the correct principal (researcher or contract owner)
3. **Monitor Funding**: Track funding contributions and verify amounts before transactions
4. **Milestone Management**: Milestones cannot be uncompleted once marked as complete
5. **Project Status**: Status transitions are permanent; ensure accuracy before updating

### Known Limitations

- Project data cannot be deleted, only deactivated
- Milestone descriptions are limited to 300 UTF-8 characters
- Success rates are integers (0-100), not decimal values
- No built-in token transfer mechanism (funding tracking only)
- Contract owner is set at deployment and cannot be changed

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party security audit of the contract code
- Comprehensive integration testing with frontend applications
- Load testing for high-volume scenarios
- Review of access control mechanisms
- Validation of all mathematical operations for overflow/underflow

## Contributing

Contributions are welcome. Please ensure:
- Code follows Clarity best practices
- All functions include proper error handling
- Test coverage for new features
- Documentation updates for API changes

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Version History

- **v1.0.0** - Initial release with core functionality
  - Project registration and management
  - Milestone tracking
  - Funding contribution tracking
  - Researcher and category statistics
