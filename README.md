# 🧙‍♂️ Harry Potter Characters App

A simple iOS app built with **SwiftUI** that displays a list of Harry Potter characters using a public API.

## Features
- Character list with name and image
- Pull-to-refresh and local search
- Detail screen showing additional character info
- Loading, error, and empty states
- Image placeholder fallback for missing images

## Tech
- SwiftUI, MVVM
- async/await (URLSession)
- iOS 16+

## API
- List endpoint: [https://hp-api.onrender.com/api/characters](https://hp-api.onrender.com/api/characters)
> Note: The detail screen demonstrates fetching individual character info; the public API does not provide a dedicated detail endpoint.
