## Summary

This PR introduces two smart contracts for analyzing workplace communication tone and sentiment on the Stacks blockchain. The system helps professionals decode whether their coworkers are being direct or passive-aggressive through message analysis.

## Changes

### New Contracts

**punctuation-psychoanalyst.clar** (229 lines)
- Analyzes punctuation patterns in messages to determine emotional context
- Interprets periods vs no punctuation as emotional indicators
- Tracks user baseline punctuation patterns over time
- Calculates tone scores based on period density, exclamation usage, and message length
- Stores detailed tone indicators including aggression markers and emotional intensity
- Provides public functions for analyzing messages and retrieving historical patterns

**emoji-sentiment-oracle.clar** (308 lines)
- Evaluates emoji sentiment to detect true intent
- Determines if emoji usage indicates genuine approval or passive aggression
- Analyzes emoji context including standalone usage, response time, and surrounding text
- Maintains an emoji sentiment database with passive-aggressive probability scores
- Tracks user emoji patterns to establish behavioral baselines
- Provides confidence levels for sentiment analysis results

### Key Features

#### Punctuation Analysis
- Period density calculation for formality detection
- Exclamation mark frequency analysis
- Question mark pattern tracking
- Comma usage monitoring
- Multi-period detection for aggressive tone
- No-punctuation detection for casual/friendly tone

#### Emoji Sentiment Detection
- Thumbs-up emoji special handling
- Context-aware sentiment scoring
- Response time analysis (immediate vs delayed)
- Standalone emoji detection
- Passive-aggressive pattern identification
- Confidence level calculation based on context depth

### Data Structures

Both contracts implement comprehensive data storage:

- **Message/Analysis Records**: Store complete analysis results with timestamps
- **User Baselines**: Track individual communication patterns over time
- **Context Indicators**: Capture environmental factors affecting interpretation
- **Sentiment Database**: Maintain emoji usage statistics and probabilities

### Contract Architecture

- No cross-contract calls or trait usage (fully independent)
- Clean Clarity syntax with proper error handling
- Read-only functions for data retrieval
- Public functions for analysis and updates
- Owner-only administrative functions
- Comprehensive validation and assertions

## Testing

All contracts have been validated with `clarinet check` and pass syntax validation successfully.

## Technical Details

- **Language**: Clarity
- **Framework**: Clarinet
- **Contract Lines**: 537 total (229 + 308)
- **Test Files**: TypeScript test scaffolds included
- **Configuration**: Updated Clarinet.toml with both contracts

## Use Cases

1. **Team Communication**: Help team members understand message tone in real-time
2. **HR Analysis**: Track communication patterns for workplace wellness initiatives
3. **Personal Development**: Improve self-awareness in digital communication
4. **Conflict Prevention**: Identify potential misunderstandings before they escalate

## Future Enhancements

- Integration of both contracts for comprehensive tone analysis
- Machine learning model training from on-chain data
- Custom emoji sentiment configuration per workspace
- Historical trend analysis and reporting
- Multi-language support for international teams
