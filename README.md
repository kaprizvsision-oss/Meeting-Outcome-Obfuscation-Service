# Meeting-Outcome-Obfuscation-Service

> Guarantees action items that are actionable only in theory.

## Overview

The Meeting-Outcome-Obfuscation-Service is a blockchain-based smart contract system built on the Stacks blockchain using Clarity. This project provides decentralized meeting management with two core contracts that humorously tackle the eternal struggle of productive meetings.

## Project Description

This system leverages blockchain technology to create immutable records of meeting agendas and minutes, with a satirical twist on common meeting inefficiencies. The smart contracts ensure transparency while acknowledging the reality of how meetings often unfold.

## Smart Contracts

### 1. agenda-sands-of-time
**Description:** Allocates 55 minutes to intros, 5 to parking lot decisions

This contract manages meeting agendas with time allocation tracking. It allows organizers to create, update, and manage agenda items while tracking time distribution across different meeting segments.

**Key Features:**
- Create and manage meeting agendas
- Track time allocation for agenda items
- Record meeting participants
- Immutable agenda history on-chain

### 2. minutes-mad-libber
**Description:** Auto-fills notes with nouns and verbs you might have used

This contract handles meeting minutes generation and storage. It provides a framework for recording meeting outcomes, action items, and decisions with a flexible note-taking system.

**Key Features:**
- Record meeting minutes with timestamps
- Store action items and decisions
- Link minutes to agenda items
- Query historical meeting records

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Tool:** Clarinet
- **Testing Framework:** Vitest
- **Version Control:** Git/GitHub

## Prerequisites

Before you begin, ensure you have the following installed:
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

## Installation

```bash
# Clone the repository
git clone https://github.com/kaprizvsision-oss/Meeting-Outcome-Obfuscation-Service.git

# Navigate to the project directory
cd Meeting-Outcome-Obfuscation-Service

# Install dependencies
npm install
```

## Usage

### Running Tests

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

### Deploying Contracts

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

### Interacting with Contracts

Use the Clarinet console to interact with deployed contracts:

```bash
clarinet console
```

## Project Structure

```
Meeting-Outcome-Obfuscation-Service/
├── contracts/
│   ├── agenda-sands-of-time.clar
│   └── minutes-mad-libber.clar
├── tests/
│   ├── agenda-sands-of-time.test.ts
│   └── minutes-mad-libber.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development Workflow

1. **Create a new contract:**
   ```bash
   clarinet contract new <contract-name>
   ```

2. **Check contract syntax:**
   ```bash
   clarinet check
   ```

3. **Run tests:**
   ```bash
   clarinet test
   ```

4. **Deploy locally:**
   ```bash
   clarinet integrate
   ```

## Contract APIs

### agenda-sands-of-time

- `create-agenda`: Create a new meeting agenda
- `add-agenda-item`: Add an item to an agenda
- `update-time-allocation`: Modify time allocations
- `get-agenda-details`: Retrieve agenda information
- `get-total-time`: Calculate total allocated time

### minutes-mad-libber

- `create-minutes`: Initialize meeting minutes
- `add-action-item`: Record action items
- `add-decision`: Document decisions
- `update-notes`: Modify meeting notes
- `get-minutes`: Retrieve meeting minutes
- `get-action-items`: Query action items

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Testing

This project uses Vitest for testing Clarity contracts. All contracts must pass syntax validation and unit tests before deployment.

```bash
# Run unit tests
npm test

# Run with coverage
npm run test:coverage
```

## Security Considerations

- All contract functions include proper authorization checks
- Input validation is performed on all public functions
- State changes are atomic and fail-safe
- Read-only functions are properly marked

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks Blockchain](https://www.stacks.co/)
- Clarity language documentation: [Clarity Book](https://book.clarity-lang.org/)

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

## Roadmap

- [x] Core contract implementation
- [x] Unit testing suite
- [ ] Web3 frontend integration
- [ ] Mainnet deployment
- [ ] Mobile app interface
- [ ] Advanced analytics dashboard

---

**Note:** This is a humorous take on meeting management. The system provides real functionality while acknowledging common meeting challenges.
