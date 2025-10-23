# Study-Buddy-Matcher

## Overview

Study-Buddy-Matcher is a decentralized smart contract system built on the Stacks blockchain using Clarity. The platform connects students with compatible study partners based on shared courses, schedules, learning preferences, and collaborative ratings.

## Purpose

The Study-Buddy-Matcher system solves the challenge of finding suitable study partners in educational environments. By leveraging blockchain technology, it creates a transparent, trustless matching system where students can:

- Find study partners with overlapping courses and compatible schedules
- Coordinate meeting times based on calendar availability
- Build reputation through peer ratings
- Access decentralized matching without central authority manipulation

## System Architecture

The Study-Buddy-Matcher consists of two primary smart contracts:

### 1. Calendar-Sync Contract

The calendar-sync contract manages student availability and schedule coordination:

- **Availability Management**: Students register their free time slots for study sessions
- **Conflict Detection**: Automatically identifies scheduling conflicts between potential study partners
- **Meeting Time Suggestions**: Proposes optimal meeting times based on mutual availability
- **Integration Points**: Designed to handle external calendar data (Google Calendar, Outlook) through off-chain integration

### 2. Matching-Engine Contract

The matching-engine contract implements the core pairing algorithm:

- **Student Profiles**: Maintains student information including courses, timezones, and study preferences
- **Course Overlap Analysis**: Identifies students enrolled in similar subjects
- **Preference Matching**: Pairs students based on compatible learning styles (visual, auditory, kinesthetic, etc.)
- **Rating System**: Tracks peer ratings to match students with reliable study partners
- **Timezone Compatibility**: Ensures matched partners can coordinate across different timezones

## Key Features

- **Decentralized Matching**: No central authority controls the matching algorithm
- **Transparent Ratings**: All peer ratings are recorded on-chain for accountability
- **Privacy-Focused**: Students control what information they share
- **Flexible Scheduling**: Accommodates various time zones and availability patterns
- **Quality Assurance**: Rating system encourages positive study partnerships

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

## Use Cases

1. **University Students**: Find study groups for exam preparation
2. **Online Learners**: Connect with peers in remote learning programs
3. **Professional Certification**: Match with others preparing for the same certifications
4. **Language Exchange**: Pair learners of complementary languages
5. **Research Collaboration**: Connect students working on similar research topics

## Getting Started

### Prerequisites

- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/damilolaezikwe-dot/Study-Buddy-Matcher.git

# Navigate to project directory
cd Study-Buddy-Matcher

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Interaction

### Registering a Student Profile

Students create profiles with their course information, timezone, and preferences:

```clarity
(contract-call? .matching-engine register-student 
  (list "CS101" "MATH201") 
  "UTC-5" 
  "visual-learner")
```

### Adding Availability

Students register their available time slots:

```clarity
(contract-call? .calendar-sync add-availability 
  u1704067200 ; start timestamp
  u1704070800) ; end timestamp
```

### Finding Matches

The system suggests compatible study partners:

```clarity
(contract-call? .matching-engine find-matches tx-sender)
```

## Development

### Project Structure

```
Study-Buddy-Matcher/
├── contracts/
│   ├── calendar-sync.clar
│   └── matching-engine.clar
├── tests/
│   ├── calendar-sync_test.ts
│   └── matching-engine_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

### Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Security Considerations

- All student data is publicly visible on-chain; sensitive information should be hashed or kept off-chain
- Rating manipulation is mitigated through on-chain transparency
- Smart contracts are immutable once deployed; thorough testing is essential

## Future Enhancements

- Integration with decentralized identity solutions
- Off-chain calendar integration through oracles
- Advanced matching algorithms using machine learning
- Reputation staking to prevent rating manipulation
- Study session token rewards for active participants

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License.

## Contact

For questions or collaboration inquiries, please open an issue in the repository.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
