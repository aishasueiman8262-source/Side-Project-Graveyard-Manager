# Side-Project-Graveyard-Manager

> Catalogs abandoned repos with 'Initial commit' as their legacy.

## Overview

Side-Project-Graveyard-Manager is a decentralized smart contract system built on the Stacks blockchain using Clarity. This project provides a humorous yet practical solution for tracking and managing abandoned side projects, measuring enthusiasm decay, and archiving projects with dignity.

## Features

### 🎯 Enthusiasm Timer
Track the lifecycle of project motivation from the initial spark of "this will make me rich" to the inevitable 3am reality check. This contract measures:
- Project creation timestamps
- Motivation levels over time
- Reality check markers
- Enthusiasm decay rates

### 📦 Archive Organizer
Moves projects to the 'definitely-never' folder with dignity and respect. Features include:
- Organized archiving system
- Project metadata preservation
- Graceful transition tracking
- Historical record keeping

## Smart Contracts

### 1. this-will-make-me-rich-enthusiasm-timer
Tracks motivation lifespan from idea to 3am reality check. This contract provides mechanisms to:
- Register new project ideas
- Log enthusiasm levels
- Mark reality check moments
- Calculate motivation decay

### 2. maybe-someday-archive-organizer
Moves projects to 'definitely-never' folder with dignity. This contract handles:
- Project archival workflows
- Status transitions
- Metadata management
- Archive organization

## Technology Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Framework**: Clarinet
- **Testing**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/aishasueiman8262-source/Side-Project-Graveyard-Manager.git

# Navigate to project directory
cd Side-Project-Graveyard-Manager

# Install dependencies
npm install
```

### Running Tests

```bash
# Check contract syntax
clarinet check

# Run test suite
npm test
```

### Deployment

```bash
# Test on local devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Architecture

The system is built with two independent smart contracts that work together to manage the lifecycle of side projects:

1. **Enthusiasm Timer**: Tracks the temporal and emotional aspects of project development
2. **Archive Organizer**: Manages the final resting place of projects with care

Both contracts are designed to be simple, efficient, and gas-optimized while maintaining full functionality.

## Usage Examples

### Registering a New Project
```clarity
;; Register your next big idea
(contract-call? .this-will-make-me-rich-enthusiasm-timer register-project "My Revolutionary App")
```

### Archiving a Project
```clarity
;; Move to the graveyard with dignity
(contract-call? .maybe-someday-archive-organizer archive-project u1 "Lost motivation")
```

## Development Roadmap

- [x] Core contract development
- [x] Basic enthusiasm tracking
- [x] Archive management system
- [ ] Web interface
- [ ] Analytics dashboard
- [ ] Community features

## Contributing

Contributions are welcome! Whether your project made it or ended up in the graveyard, your experience can help others.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- To all the side projects that never made it past "Initial commit"
- The countless 3am reality checks
- The "I'll finish this someday" folder on everyone's desktop

## Support

For support, open an issue on GitHub or reach out to the community.

---

**Remember**: Every abandoned project is a lesson learned. This graveyard honors your journey. 🪦
