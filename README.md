# Slack Message Tone Detector

## Overview

The Slack Message Tone Detector is a blockchain-based smart contract system designed to analyze workplace communication tone and sentiment. This project helps professionals decode whether their coworkers are being direct or passive-aggressive through message analysis.

## Description

Analyzes whether your coworker is actually mad or just direct. This system provides objective tone analysis for workplace messages, helping to reduce miscommunication and improve team dynamics.

## Features

### 1. Punctuation Psychoanalyst Contract
Interprets periods vs no punctuation as emotional indicators. This contract analyzes punctuation patterns in messages to determine emotional context:
- Analyzes period usage and frequency
- Detects punctuation-based emotional indicators
- Provides sentiment scores based on punctuation patterns
- Tracks historical punctuation patterns per user

### 2. Emoji Sentiment Oracle Contract
Determines if 👍 is genuine approval or passive aggression. This contract evaluates emoji usage to detect true sentiment:
- Analyzes emoji context and usage patterns
- Detects passive-aggressive emoji usage
- Provides confidence scores for emoji sentiment
- Maintains emoji sentiment database

## Smart Contract Architecture

The system consists of two independent smart contracts:

1. **punctuation-psychoanalyst.clar** - Handles all punctuation-based tone analysis
2. **emoji-sentiment-oracle.clar** - Manages emoji sentiment detection

Both contracts are designed to work independently without cross-contract calls, ensuring modularity and ease of testing.

## Technical Stack

- **Language**: Clarity
- **Framework**: Clarinet
- **Blockchain**: Stacks
- **Testing**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/aminaabubakar9097-creator/Slack-Message-Tone-Detector.git
cd Slack-Message-Tone-Detector
```

2. Install dependencies:
```bash
npm install
```

### Running Tests

```bash
clarinet test
```

### Checking Contract Syntax

```bash
clarinet check
```

## Contract Functions

### Punctuation Psychoanalyst

- `analyze-punctuation`: Analyzes message punctuation patterns
- `get-tone-score`: Retrieves tone score for analyzed message
- `update-user-pattern`: Updates user's punctuation pattern history
- `get-user-baseline`: Gets user's baseline punctuation usage

### Emoji Sentiment Oracle

- `analyze-emoji`: Evaluates emoji sentiment in context
- `detect-passive-aggression`: Identifies passive-aggressive emoji usage
- `get-sentiment-score`: Returns sentiment confidence score
- `record-emoji-pattern`: Records emoji usage patterns

## Use Cases

- **Team Communication**: Help team members understand message tone
- **HR Analysis**: Track communication patterns for workplace wellness
- **Personal Development**: Improve self-awareness in digital communication
- **Conflict Prevention**: Identify potential misunderstandings early

## Data Privacy

All analysis is performed on-chain with user consent. No personal messages are stored; only anonymized tone patterns are recorded for improving analysis accuracy.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Author

Created by aminaabubakar9097-creator

## Support

For issues, questions, or contributions, please open an issue in the GitHub repository.
