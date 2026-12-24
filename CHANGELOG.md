# Changelog

## Unreleased

## [0.7.1] 2026-12-24
### Fixed
- In a `Form` on the Mac, fields no longer show their label twice or align text to the right

## [0.7.0] 2026-12-23
### Added
- Cards on the free plan say "Powered by Signup Cards" below the form

### Fixed
- The privacy policy link is no longer bright blue on the Mac

## [0.6.0] 2026-12-23
A new start, for the new Signup Cards service. Earlier versions no longer work.

### Added
- `SignupCard`, a SwiftUI card for iOS and macOS
- `Subscription`, for building your own interface
- A guide, which Xcode can show with its documentation
- The device remembers who is subscribed, so people can unsubscribe at any time

### Changed
- Needs iOS 17 or macOS 14
- Lists are identified by a public key, so no API key is needed in the app

### Removed
- `MailingList`, custom fields, tags, and separate first and last names
- The Mocker dependency

## [0.5.0] 2026-02-21
### Changed
- Rename project to 'SignupCards'
- Update HTTP client to use new endpoint (at api.signup.cards)


## [0.4.0] 2024-05-25
### Added
- New `unsubscribe` method added


## [0.3.0] 2024-05-07
### Added
- Add Privacy Manifest
- Extra attributes for subscribers (first name, last name, (full) name, tags, fields)

### Changed
- Update macOS and Swift versions in Cocoapod


## [0.2.0] 2024-05-03
### Added
- Make library available on Cocoapods


## [0.1.0] 2024-05-01
### Added
- Subscribe API for mailing lists
- Add macOS & iOS platforms
