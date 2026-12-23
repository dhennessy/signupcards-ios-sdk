# SignupCards

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fdhennessy%2Fsignupcards-ios-sdk%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/dhennessy/signupcards-ios-sdk)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fdhennessy%2Fsignupcards-ios-sdk%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/dhennessy/signupcards-ios-sdk)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow)

A SwiftUI card that lets people join your mailing list from your iOS or Mac app, and leave it again from the same place.

```swift
import SignupCards

SignupCard("YOUR_LIST")
```

[Signup Cards](https://signup.cards) is in development, and you can't create your own lists yet. Join the list there to hear when you can.

## Requirements

- iOS 17 or macOS 14
- Xcode 16
- In a sandboxed Mac app, turn on **Outgoing Connections (Client)** under Signing & Capabilities

For more than the basics, read the [guide](https://signup.cards/docs/ios). It is also in the package, so you can open it in Xcode under **Product > Build Documentation**.

## Installation

In Xcode, choose **File > Add Package Dependencies** and enter `https://github.com/dhennessy/signupcards-ios-sdk`.

## The card

The card handles everything: signing up, asking people to confirm by email, remembering that they are subscribed, and unsubscribing. Its wording and look come from your dashboard, so you can change them without releasing an update. It keeps the last design it fetched for when people are offline.

Your list's key is not a secret. It identifies the list but gives no access to it.

### Changing the look in code

```swift
SignupCard("YOUR_LIST")
    .signupCardStyle(accent: .orange, corners: .pill, theme: .dark)
```

In a `List` or `Form`, where each row already looks like a card, hide the card's own background:

```swift
Form {
    SignupCard("YOUR_LIST")
        .signupCardStyle(showsBackground: false)
}
```

## Your own interface

Use `Subscription` to build your own. Everything showing the same list stays in step.

```swift
let subscription = Subscription.list("YOUR_LIST")

subscription.status                                    // .notSubscribed, .unconfirmed or .subscribed
try await subscription.subscribe(email: "alice@example.com")
try await subscription.unsubscribe()
await subscription.refresh()                           // Check for changes made by email
```

`status` is observable, so SwiftUI views update by themselves. Errors have a `localizedDescription` you can show to people.

After someone unsubscribes, tell them: "If you signed up before on another device, check your email to finish." The service cannot tell you when this applies, because that would reveal who is on your list.

## Privacy

The package includes a privacy manifest. It collects the email address people type, and their name if your list asks for it. It does no tracking. Include both in your app's privacy details on App Store Connect if you use them.

## Reporting issues

Please use [GitHub Issues](https://github.com/dhennessy/signupcards-ios-sdk/issues).

## License

MIT. See [LICENSE.md](LICENSE.md).
