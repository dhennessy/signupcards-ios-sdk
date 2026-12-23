# Add a card to your iOS or Mac app

Show a signup card in a SwiftUI app, make it look at home, and handle the rest yourself if you want to.

## Before you start

You need:

- iOS 17 or macOS 14, or later
- Xcode 16 or later
- Your list's key, from **Add to your app** in the [dashboard](https://app.signup.cards)

The key is not a secret. It says which list to use, but gives no access to the people on it.

## Install the package

1. In Xcode, choose **File > Add Package Dependencies**.
2. Enter `https://github.com/dhennessy/signupcards-ios-sdk`.
3. Add the **SignupCards** library to your app.

**In a sandboxed Mac app,** also turn on **Outgoing Connections (Client)** under **Signing & Capabilities > App Sandbox**. Without it, the card cannot connect.

## Show the card

Put it anywhere in your app:

```swift
import SignupCards
import SwiftUI

struct StayInTouchView: View {
    var body: some View {
        SignupCard("YOUR_LIST")
            .padding()
    }
}
```

That is all you need. The card signs people up, asks them to check their email if your list needs confirmation, remembers that they are subscribed, and lets them unsubscribe.

**Where to put it.** People are more likely to sign up once your app has been useful to them. Below your main content, at the end of onboarding, or in your settings are all good places. Settings is worth having in any case, because it gives people somewhere to unsubscribe.

## In a list or form

Each row of a `List` or `Form` already looks like a card, so hide the card's own background:

```swift
Form {
    Section {
        SignupCard("YOUR_LIST")
            .signupCardStyle(showsBackground: false)
    }
}
```

## Change how it looks

Set the text, colour, corners, and light or dark look under **Design** in the dashboard. You can choose different ones for iOS and Mac. Changes appear the next time someone opens your app, without an update.

To change the look in code instead, use `signupCardStyle`. It replaces only what you give it, and applies to every card inside the view:

```swift
SignupCard("YOUR_LIST")
    .signupCardStyle(accent: .orange, corners: .pill, theme: .dark)
```

| Option | Values |
| --- | --- |
| `accent` | Any `Color`. The button's text turns black or white to stay readable |
| `corners` | `.square`, `.rounded` or `.pill` |
| `theme` | `.auto` to match the device, `.light` or `.dark` |
| `showsBackground` | `false` to hide the card's background and edge |

## Use it from UIKit or AppKit

Wrap the card in a hosting controller:

```swift
let controller = UIHostingController(rootView: SignupCard("YOUR_LIST").padding())
present(controller, animated: true)
```

In AppKit, use `NSHostingController` in the same way.

## Build your own interface

If a card does not suit your app, use `Subscription` directly. It is observable, so SwiftUI views that read it update by themselves:

```swift
struct NewsletterView: View {
    private let subscription = Subscription.list("YOUR_LIST")

    @State private var email = ""
    @State private var problem: String?

    var body: some View {
        switch subscription.status {
        case .notSubscribed:
            TextField("Email", text: $email)
            Button("Sign up") {
                run { try await subscription.subscribe(email: email) }
            }
        case .unconfirmed:
            Text("Check your email to confirm.")
        case .subscribed:
            Button("Unsubscribe") {
                run { try await subscription.unsubscribe() }
            }
        }
        if let problem {
            Text(problem)
        }
    }

    private func run(_ action: @escaping () async throws -> Void) {
        Task {
            do {
                try await action()
                problem = nil
            } catch {
                problem = error.localizedDescription
            }
        }
    }
}
```

Everything that shows the same list shares one subscription, so a switch in your settings always agrees with a card elsewhere.

There are three things to do yourself:

- **Check for changes.** People confirm, and sometimes unsubscribe, from an email. Call `await subscription.refresh()` when your view appears and when your app becomes active.
- **Always offer a way to unsubscribe.**
- **After someone unsubscribes, say:** "If you signed up before on another device, check your email to finish." The service cannot tell you when this applies, because that would reveal who is on your list.

Errors are of the type `SignupCardsError`, and their `localizedDescription` is suitable for showing to people.

## When people are offline

The card shows the last design it fetched, or a built-in one if it has never fetched any. Signing up and unsubscribing need a connection. If they fail, the card says so, and people can try again.

## Privacy

- The package collects the email address people type, and their name if your list asks for it. It does no tracking.
- It includes a privacy manifest. In App Store Connect, add **Email Address** to your app's privacy details, and **Name** if you ask for it.
- Add a link to your privacy policy under **Settings** in the dashboard, and the card will show it.
- A small token is kept in your app's user defaults, so that the card remembers who is subscribed. Deleting the app deletes it.

## If something is wrong

| What you see | What to check |
| --- | --- |
| "This list does not exist." | The key is wrong, or the list has been deleted |
| "Could not connect." in a Mac app | **Outgoing Connections (Client)** is turned off |
| "Too many sign-ups." while testing | Only 5 people a minute can sign up from one connection. Wait a minute |
| A design change does not appear | Changes can take a minute. Then leave the app and come back |
| The confirmation email does not arrive | Look in spam. Each address is sent at most 5 emails a day, across all lists |

## See also

- [Add a card to your website](https://signup.cards/docs/web)
- [The card API](https://signup.cards/docs/api), for other platforms
