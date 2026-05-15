crerated by Zadoja Rita
# Music Player Architecture MVP

A lightweight, server-rendered Music Player application built with Ruby, Sinatra, and ActiveRecord. This project serves as an architectural "skeleton" designed to demonstrate clean code practices, GoF design patterns, and SOLID principles without relying on a persistent, physical database.

## 📝 Task Requirements

This project was built to satisfy the following core requirements:
* **Format Support:** Must support MP3, WAV, and FLAC formats.
* **Reactive UI:** The UI must update automatically when the track or volume changes.
* **Global Settings:** Application settings (e.g., volume, theme) must exist as a single instance for the entire program.
* **Extensibility:** New audio formats must be added without modifying the core engine.
* **Playlist Navigation:** The playlist must support sequential iteration.
* **Custom Feature:** Ability to block specific artists (e.g., "Nickelback") per user, skipping their tracks automatically.

## 🏗️ Architecture & Design Patterns

To meet the requirements, the application utilizes an In-Memory SQLite database via ActiveRecord, combined with several design patterns:

* **Singleton Pattern:** The `Setting` model is restricted to a single record/instance, guaranteeing that global configurations remain unified across the application.
* **Iterator Pattern:** Implemented inside the `Track` model (`get_next_after` method). It encapsulates the logic of traversing the playlist, skipping blocked artists, and looping back to the beginning.
* **Observer Pattern:** Handled on the frontend via JavaScript. The UI acts as an observer, listening to HTML5 `<audio>` events (`volumechange`, `ended`) and communicating with the Sinatra API to dynamically update the view.
* **Factory / Strategy:** The responsibility of decoding audio formats is delegated to the HTML5 audio engine based on the `format` attribute stored in the database, fully satisfying the requirement to add new formats without altering the Ruby core.

## 🛡️ SOLID Principles Applied

* **SRP (Single Responsibility Principle):** The code is strictly separated into models. `User` manages user data, `Track` handles playlist logic and filtering, and `Setting` handles configurations. 
* **OCP (Open/Closed Principle):** The core iteration logic is closed for modification but open for extension. For example, blocking a new artist or adding a new audio format requires zero changes to the Ruby engine—it only requires adding data to the database.
* **DIP (Dependency Inversion Principle):** The playlist logic relies on abstractions (ActiveRecord scopes) rather than hardcoded arrays or file system dependencies.

## 🛠️ Tech Stack

* **Backend:** Ruby, Sinatra
* **Database:** ActiveRecord with SQLite3 (In-Memory mode `:memory:`)
* **Frontend:** HTML, CSS, JavaScript (Vanilla)
* **Testing:** RSpec, Rack-Test

## 🚀 How to Run the Project

1. **Install dependencies:**
   Make sure you have Ruby installed, then run:
   ```bash
   bundle install
