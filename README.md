# Sailboat Racing Crew Handicap Scoring

A blockchain-based marine sports platform for calculating race results, applying handicap systems, and managing regatta standings. This smart contract system ensures transparent and tamper-proof race scoring for competitive sailing events.

## Overview

The Sailboat Racing Crew Handicap Scoring platform provides a decentralized solution for sailing clubs and race committees to record finish times, apply various handicap calculations, determine corrected results, manage series standings, and coordinate awards. All race data is immutably recorded on-chain.

## Key Features

### Race Result Recording
- Record finish times for all competing boats
- Track multiple races within a regatta series
- Document weather conditions and course details
- Support various race formats (fleet, match, team)
- Handle DNS, DNF, DSQ, and other race codes

### Handicap Calculations
- Support multiple handicap systems (PHRF, IRC, ORC)
- Apply time-on-time and time-on-distance corrections
- Calculate corrected times automatically
- Adjust for boat class and ratings
- Support custom handicap formulas

### Corrected Results
- Determine fleet and class winners
- Calculate points based on Low Point System
- Handle ties and discard races
- Generate provisional and official results
- Support protest resolutions

### Series Standings Management
- Track cumulative points across multiple races
- Maintain season-long series scores
- Apply throw-out rules automatically
- Calculate championship standings
- Support multiple divisions and classes

### Awards Coordination
- Identify podium finishers per race
- Calculate series champions
- Track perpetual trophies
- Document special awards
- Maintain historical winners

## Smart Contract Architecture

The platform is built on the Stacks blockchain using Clarity smart contracts, ensuring:
- **Immutable Records**: All race results permanently recorded
- **Transparency**: Competitors can verify scoring independently
- **Automation**: Smart contracts apply handicap formulas consistently
- **Data Integrity**: Cryptographic validation prevents result tampering

## Use Cases

### Yacht Clubs
- Manage weekly club races
- Maintain season-long series
- Coordinate awards ceremonies
- Build historical race database

### Regatta Organizers
- Score multi-day events
- Handle large fleets efficiently
- Publish real-time results
- Ensure scoring transparency

### Racing Associations
- Standardize scoring across regions
- Verify championship qualifications
- Maintain rating databases
- Coordinate national rankings

### Individual Racers
- Track personal performance history
- Verify race results independently
- Compare handicap adjustments
- Monitor series standings

## Technical Benefits

- **Decentralized Scoring**: No single point of failure
- **Audit Trail**: Complete history of all calculations
- **Access Control**: Race committee permissions
- **Integration Ready**: APIs for race management software

## Getting Started

This project uses Clarinet for Clarity smart contract development.

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for deployment

### Installation
```bash
# Clone the repository
git clone https://github.com/bolarinwayusuf65/Sailboat-racing-crew-handicap-scoring.git

# Navigate to project directory
cd Sailboat-racing-crew-handicap-scoring

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development
```bash
# Run contract tests
clarinet test

# Start local development environment
clarinet integrate
```

## Project Structure
```
├── contracts/          # Clarity smart contracts
├── tests/             # Contract test files
├── settings/          # Network configuration
└── Clarinet.toml      # Project configuration
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.
