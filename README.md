# GameTracker

An iOS app for keeping track of your video game backlog. Game data comes from the
[RAWG Video Games Database API](https://rawg.io/apidocs).

## Features

- Search RAWG and add games to your collection
- Track a status (Planned, Playing, Paused, Completed, Dropped) and your own 1-5 star rating
- See average playtime, genres and the RAWG community rating with a category breakdown
- "Pick a Game for me": a random pick from your backlog, filtered by time budget and genre
- RAWG data is stored locally and only refreshed when it is missing or older than two days

## Requirements

- iOS 17.1 or newer
- A free RAWG API key from https://rawg.io/apidocs
- Developed with Xcode 27.1

## Setup

1. Clone the repository.
2. Copy `Secrets.example.xcconfig` to `Secrets.xcconfig` in the same folder.
3. Open `Secrets.xcconfig` and replace `your_key_here` with your own RAWG API key.
4. Open `GameTracker.xcodeproj` and run the app.

`Secrets.xcconfig` is listed in `.gitignore`, so your key stays out of the repository.

## Attribution

Game data and images are provided by RAWG: https://rawg.io
