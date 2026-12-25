# Changelog

Image versions follow the NSD version.

## [4.15.4] - 2026-12-25

### Added
- Image tag with the NSD version next to `latest`.
- Tests on every pull request and before publishing.

### Changed
- NSD 4.15.4 on Alpine 3.25.
- Two-stage build: the runtime image contains no build dependencies.
- The NLnet Labs release key is stored in the repository, the build does not
  query key servers.

### Removed
- Build arguments `GPG_SHORTID`, `GPG_FINGERPRINT` and `SHA256_HASH`; the hash is
  now `NSD_SHA256`.
- Travis CI configuration.

### Security
- Includes the NSD fixes from 4.14.3, 4.15.1 and 4.15.3, among them
  CVE-2026-18916: a remote client could crash the TCP server processes.
