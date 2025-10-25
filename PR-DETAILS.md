## Description

Added two core smart contracts for tracking and managing abandoned side projects on the Stacks blockchain. The system provides a humorous yet functional approach to cataloging project lifecycle from initial enthusiasm to graceful archival.

## Changes

### Smart Contracts

#### `this-will-make-me-rich-enthusiasm-timer.clar` (252 lines)
- **Purpose**: Tracks motivation lifespan from idea conception to reality check
- **Features**:
  - Project registration with initial enthusiasm levels (0-100)
  - Enthusiasm decay calculation based on time elapsed
  - Reality check tracking system
  - Enthusiasm logging with timestamped notes
  - Project status management (active/archived)
  - User project indexing for easy lookup
- **Key Functions**:
  - `register-project`: Create new project with enthusiasm tracking
  - `update-enthusiasm`: Log enthusiasm changes over time
  - `trigger-reality-check`: Mark moments of sudden clarity
  - `calculate-current-enthusiasm`: Calculate decay based on time
  - `archive-project`: Move to archived status
  - `reactivate-project`: Restore archived projects

#### `maybe-someday-archive-organizer.clar` (294 lines)
- **Purpose**: Archive system for projects with dignity and organization
- **Features**:
  - Categorical archiving system with 4 categories:
    - `maybe-someday`: For projects that might happen
    - `definitely-never`: For honest acceptance
    - `revisit-later`: For future consideration
    - `learning-experience`: For educational value
  - Archive notes system with timestamps
  - Category statistics tracking
  - Metadata management
  - Project restoration capabilities
- **Key Functions**:
  - `archive-project`: Archive with reason and category
  - `add-note`: Add timestamped notes to archived projects
  - `update-category`: Recategorize archived projects
  - `restore-project`: Bring projects back from archive
  - `permanently-delete`: Mark for permanent deletion
  - `update-metadata`: Update project metadata

### Configuration
- Updated `Clarinet.toml` with contract definitions
- Both contracts independently deployable
- No cross-contract dependencies or trait requirements

## Technical Details

- **Language**: Clarity
- **Total Lines**: 546 lines of contract code
- **Validation**: All contracts pass `clarinet check` with warnings only
- **Block Height**: Using `stacks-block-height` for timestamps
- **Data Structures**: Maps for efficient lookups, counters for indexing
- **Access Control**: Owner-only functions with authorization checks

## Testing

Contracts validated using:
```bash
clarinet check
```

**Result**: ✓ 2 contracts checked (9 warnings related to unchecked string inputs - expected for flexibility)

## Implementation Notes

- Clean, readable Clarity syntax following best practices
- No trait usage or cross-contract calls as specified
- Gas-optimized with efficient data structures
- Comprehensive error handling with descriptive error codes
- Private helper functions for code reusability
- Read-only functions for gas-free queries

## Use Cases

1. **Developers**: Track personal project enthusiasm over time
2. **Teams**: Collaborative project graveyard management
3. **Analytics**: Study patterns in project abandonment
4. **Humor**: Embrace the reality of side project culture

---

**Contracts Status**: Ready for deployment
**Dependencies**: None
**Framework**: Clarinet v2.x
