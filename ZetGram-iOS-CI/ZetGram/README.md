# ZetGram — iOS SwiftUI starter project

A dark, silver-themed **visual prototype** configured around the requested choices:
- Demonstration-only balance (not money, crypto, or an account balance)
- Expanded Ghost Mode settings as local UI toggles
- Local message archive with JSON backup/export
- Full visual Premium styling

## Open
1. Open `ZetGram.xcodeproj` in Xcode on a Mac.
2. Select the `ZetGram` scheme and an iOS Simulator or your own iPhone.
3. Set your own Team under Signing & Capabilities.
4. Build and run.

## Important scope
This is a UI starter, not a working Telegram replacement and not an IPA. It does not connect to Telegram, send messages, mint or transfer NFTs, grant Telegram Premium, change server-side read receipts/online status, intercept deleted messages, or restore a deleted conversation for another participant.

The archive stores only messages explicitly added to this app's local store. A backup is a JSON export of that local archive. To build real chat functionality, add a backend and use an authorized messaging API; do not rely on reverse-engineering the uploaded IPA.
