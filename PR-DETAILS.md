## Overview

This pull request introduces the core smart contract functionality for the Study-Buddy-Matcher platform. Two Clarity contracts have been implemented to enable decentralized student matching and calendar coordination for collaborative study sessions.

## Changes

### New Contracts

#### 1. **calendar-sync.clar** (229 lines)
A comprehensive calendar management contract that handles student availability and scheduling:

- **Availability Management**: Students can register, update, and remove availability slots
- **Calendar Integration**: Support for external calendar providers (Google Calendar, Outlook)
- **Conflict Detection**: Identifies scheduling conflicts between potential study partners
- **Meeting Suggestions**: Proposes optimal meeting times based on mutual availability
- **Slot Validation**: Enforces minimum duration requirements and slot count limits

**Key Functions**:
- `add-availability-slot` - Register time slots when students are available
- `update-slot-status` - Modify slot status (available, booked, cancelled)
- `detect-conflict` - Check for scheduling conflicts between two students
- `suggest-meeting-time` - Generate meeting time proposals
- `register-calendar-integration` - Link external calendar providers

#### 2. **matching-engine.clar** (311 lines)
The core matching algorithm that pairs students based on multiple compatibility factors:

- **Student Profiles**: Comprehensive profile management with courses, timezone, and learning preferences
- **Course Matching**: Identifies students enrolled in overlapping subjects
- **Compatibility Scoring**: Calculates match scores based on timezone, learning style, and ratings
- **Peer Ratings**: Reputation system to track study partner quality
- **Match History**: Tracks partnerships, session completion, and match status
- **Study Preferences**: Customizable preferences for session length, group size, and communication methods

**Key Functions**:
- `register-student` - Create a new student profile with courses and preferences
- `create-match` - Establish a study partnership between compatible students
- `rate-student` - Submit peer ratings after study sessions
- `update-courses` - Modify enrolled course list
- `set-study-preferences` - Configure personal study preferences
- `complete-session` - Track completed study sessions

## Technical Details

### Data Structures

**calendar-sync.clar**:
- `availability-slots` - Stores time slots with recurrence patterns
- `meeting-suggestions` - Records proposed meeting times with confidence scores
- `calendar-integration` - Tracks external calendar sync status

**matching-engine.clar**:
- `student-profiles` - Core student information and statistics
- `student-ratings` - Peer review and feedback system
- `match-history` - Partnership tracking and session counts
- `study-preferences` - Individual study preferences

### Error Handling

Both contracts implement comprehensive error codes:
- Calendar-sync: 7 error types (ERR-UNAUTHORIZED through ERR-CONFLICT-DETECTED)
- Matching-engine: 7 error types (ERR-UNAUTHORIZED through ERR-INVALID-PREFERENCE)

### Validation

- Time slot validation ensures minimum 1-hour duration
- Rating system limited to 1-5 scale
- Maximum 50 availability slots per student
- Maximum 10 courses per student profile
- Match threshold of 60+ required for partnership creation

## Testing Status

- ✅ Contracts pass `clarinet check` with 0 errors
- ⚠️ 15 warnings for unchecked input data (acceptable for this implementation)
- 🧪 Test files generated: `calendar-sync.test.ts` and `matching-engine.test.ts`

## Impact

This implementation provides the foundational infrastructure for the Study-Buddy-Matcher platform:

1. **Decentralized Matching**: No central authority controls student pairings
2. **Transparent Reputation**: All ratings recorded on-chain
3. **Flexible Scheduling**: Multi-timezone support with conflict detection
4. **Quality Assurance**: Peer rating system encourages reliable partnerships
5. **Scalability**: Efficient data structures support growing user base

## Future Enhancements

- Implement list iteration for comprehensive course overlap analysis
- Add batch operations for multiple availability slots
- Integrate with decentralized identity systems
- Develop off-chain indexing for faster match queries
- Add token rewards for active participation

## Deployment Notes

- No cross-contract calls or trait dependencies
- Contracts are independent and can be deployed separately
- All functions use standard Clarity syntax and data types
- Compatible with Stacks mainnet and testnets
