# Code signing policy

Liberty Fox is an independent Windows fork of [Mozilla Firefox](https://github.com/mozilla-firefox/firefox). No SignPath approval or sponsorship is claimed. No release should be described as signed unless the Authenticode signature and timestamp have been verified.

The attribution below applies only to releases signed after acceptance under the Foundation program.

Free code signing provided by [SignPath.io](https://about.signpath.io/), certificate by [SignPath Foundation](https://signpath.org/).

## Responsibility

The designated maintainer for this repository is [@jusdp](https://github.com/jusdp). The initial proposed committer, reviewer of external contributions and signing approver is @jusdp. Confirm these assignments and enforce MFA before activation. Contributors cannot authorize their own external pull requests. Each signing request requires a manual release decision in SignPath after inspecting the commit, reviews, build log and artifacts.

Only the native app/firefox.exe compiled from this repository is submitted. The ZIP, libraries, updater script and upstream components are outside this signature. The GitHub release includes a SHA-256 checksum for integrity. Verify the certificate fingerprint through a trusted channel. Report suspected misuse via [GitHub Security](https://github.com/jusdp/liberty-fox/security).

See the [privacy policy](PRIVACY.md) and [release procedure](RELEASE.md).
